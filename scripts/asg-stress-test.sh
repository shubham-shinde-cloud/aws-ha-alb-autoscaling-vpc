#!/usr/bin/env bash
# Safe CPU load generator to validate AWS Auto Scaling target tracking (cpu-50-policy)
set -euo pipefail

DURATION_SEC="${1:-180}"
echo "Starting controlled CPU load for ${DURATION_SEC}s to trigger CloudWatch AlarmHigh..."
echo "Press Ctrl+C to abort early."

if command -v stress-ng >/dev/null 2>&1; then
  stress-ng --cpu 2 --timeout "${DURATION_SEC}s"
else
  # Pure bash fallback across available CPU cores
  CORES=$(nproc || echo 2)
  PIDS=()
  for _ in $(seq 1 "${CORES}"); do
    (while true; do :; done) &
    PIDS+=($!)
  done
  sleep "${DURATION_SEC}"
  kill "${PIDS[@]}" 2>/dev/null || true
fi

echo "Load test complete. Inspect Auto Scaling Activity History in AWS Console."
