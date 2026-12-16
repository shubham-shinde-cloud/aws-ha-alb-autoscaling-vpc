#!/usr/bin/env bash
# Mount an Amazon EFS filesystem persistently via NFSv4.1 on Amazon Linux 2023
set -euo pipefail

EFS_MOUNT_IP="${1:-172.31.29.98}"
MOUNT_POINT="${2:-/mnt}"
FSTAB_LINE="${EFS_MOUNT_IP}:/ ${MOUNT_POINT} nfs4 defaults,_netdev 0 0"

echo "[1/4] Installing nfs-utils..."
sudo dnf install -y nfs-utils

echo "[2/4] Ensuring mount point ${MOUNT_POINT} exists..."
sudo mkdir -p "${MOUNT_POINT}"

echo "[3/4] Adding persistent entry to /etc/fstab (if absent)..."
if ! grep -qF "${EFS_MOUNT_IP}:/" /etc/fstab; then
  echo "${FSTAB_LINE}" | sudo tee -a /etc/fstab >/dev/null
fi

echo "[4/4] Mounting and verifying NFSv4..."
sudo mount -a
df -hT "${MOUNT_POINT}"
findmnt "${MOUNT_POINT}"
