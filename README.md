<div align="center">

# 🌐 AWS High-Availability VPC, ALB, Auto Scaling & EFS Lab

### Custom VPC Subnetting · Application Load Balancer · CPU Target-Tracking ASG · Persistent NFSv4 EFS

[![AWS VPC](https://img.shields.io/badge/AWS-Custom_VPC-05070D?style=for-the-badge&logo=amazonaws&logoColor=00F5FF&labelColor=0B132B&color=00F5FF)](https://aws.amazon.com/vpc/)
[![ALB + ASG](https://img.shields.io/badge/AWS-ALB_%2B_Auto_Scaling-05070D?style=for-the-badge&logo=amazonaws&logoColor=39FF14&labelColor=0B132B&color=39FF14)](https://aws.amazon.com/autoscaling/)
[![Amazon EFS](https://img.shields.io/badge/AWS-EFS_NFSv4.1-05070D?style=for-the-badge&logo=amazonaws&logoColor=9D4EDD&labelColor=0B132B&color=9D4EDD)](https://aws.amazon.com/efs/)
[![License: MIT](https://img.shields.io/badge/License-MIT-05070D?style=for-the-badge&color=4361EE)](LICENSE)

> Three hands-on AWS Infrastructure & Linux Operations labs documenting **custom VPC CIDR design & routing**, **multi-AZ Application Load Balancing with CloudWatch-driven EC2 Auto Scaling**, and **persistent Amazon EFS NFSv4.1 mounts** on Amazon Linux 2023.

</div>

---

## 🏗️ Lab Architecture Blueprint

<div align="center">
  <img src="assets/architecture.svg" alt="AWS VPC, ALB, Auto Scaling and EFS Lab Architecture" width="100%" />
</div>

---

## 📊 Verified Infrastructure Summary

| Module | AWS Region | Key Resources & Configuration | Verification Evidence |
|---|---|---|---|
| **01 · Custom VPC & Routing** | `eu-west-3` (Paris) | `my-vpc` (`10.0.0.0/16`), `public-subnet` (`10.0.1.0/24`), `private-subnet` (`10.0.2.0/24`), `my-route-table`, EC2 `my-demo` (`t3.micro`) | `ping 8.8.8.8` (`0%` packet loss) |
| **02 · ALB + Auto Scaling** | `eu-west-3` (Paris) | Internet-facing `asg-demo-alb` (3 AZs), `asg-tg-80` (HTTP `:80`), Launch Template `ASG-template`, `demo-ASG` (`1–3` capacity), `cpu-50-policy` | CloudWatch `AlarmHigh` scaled `1 → 2 → 3` healthy EC2s across `eu-west-3a/3b/3c` |
| **03 · Amazon EFS Storage** | `ap-southeast-1` (Singapore) | EFS `fs-0b6474e6713a3d6b0`, Mount Target `172.31.29.98`, SG TCP `2049` (NFS) & `22` (SSH), EC2 `EFS-demo-server`, `/etc/fstab` `nfs4` mount at `/mnt` | `df -hT`, `mount \| grep nfs`, `findmnt /mnt`, `mkdir data{1..20}` |

---

## 📁 Repository Contents

```text
aws-ha-alb-autoscaling-vpc/
├── assets/
│   └── architecture.svg                  # 3-module AWS infrastructure diagram
├── scripts/
│   ├── asg-stress-test.sh                # Controlled CPU load script for ASG validation
│   └── mount-efs.sh                      # Persistent NFSv4 /etc/fstab EFS mount helper
├── screenshots/
│   ├── 01-vpc-networking/                # 5 sequenced VPC & connectivity screenshots
│   ├── 02-alb-autoscaling/               # 7 sequenced ALB, Target Group & ASG screenshots
│   └── 03-efs-storage/                   # 6 sequenced EFS, SG & fstab mount screenshots
├── LICENSE
└── README.md
```

---

## 📸 Module 01 — Custom VPC, Subnets & Routing (`eu-west-3`)

| 1. Custom VPC (`10.0.0.0/16`) | 2. Public & Private Subnets |
|---|---|
| ![Custom VPC](screenshots/01-vpc-networking/01-custom-vpc-cidr.png) | ![Public and Private Subnets](screenshots/01-vpc-networking/02-public-private-subnets.png) |

| 3. Custom Route Table Associations | 4. EC2 `my-demo` (`t3.micro`, 3/3 Checks) |
|---|---|
| ![Route Tables](screenshots/01-vpc-networking/03-route-table-associations.png) | ![EC2 Running](screenshots/01-vpc-networking/04-ec2-instance-running.png) |

<details open>
  <summary><strong>5. Outbound ICMP Connectivity Verification (Amazon Linux 2023)</strong></summary>
  <br/>
  <img src="screenshots/01-vpc-networking/05-icmp-connectivity-test.png" alt="ICMP ping 8.8.8.8 verification inside VPC EC2 instance" width="100%" />
</details>

---

## 📸 Module 02 — Application Load Balancer & CPU Auto Scaling (`eu-west-3`)

- **Load Balancer:** `asg-demo-alb` (Application, Internet-facing, IPv4, 3 Availability Zones)
- **Target Group:** `asg-tg-80` (HTTP port `80`, Instance target type)
- **Auto Scaling Group:** `demo-ASG` (`Min: 1`, `Desired: 2`, `Max: 3`) using `cpu-50-policy` (Target Tracking at `50%` Average CPU utilization)
- **Scale-Out Verification:** Tested with [scripts/asg-stress-test.sh](scripts/asg-stress-test.sh); CloudWatch alarm `TargetTracking-demo-ASG-AlarmHigh-*` triggered scale-out from `2 → 3` instances distributed across `eu-west-3a`, `eu-west-3b`, and `eu-west-3c`.

| 1. Internet-Facing ALB (`Active`) | 2. Target Group (`asg-tg-80`, HTTP `:80`) |
|---|---|
| ![ALB Active](screenshots/02-alb-autoscaling/01-alb-load-balancer-active.png) | ![Target Group](screenshots/02-alb-autoscaling/02-target-group-http-80.png) |

| 3. ASG & Launch Template Review | 4. `cpu-50-policy` Target Tracking Rule |
|---|---|
| ![ASG Launch Template](screenshots/02-alb-autoscaling/03-asg-launch-template-review.png) | ![CPU 50 Policy](screenshots/02-alb-autoscaling/04-asg-cpu50-scaling-policy.png) |

| 5. Initial 2-Instance Deployment | 6. CloudWatch `AlarmHigh` Scale-Out Log |
|---|---|
| ![Initial 2 Instances](screenshots/02-alb-autoscaling/05-ec2-initial-two-instances.png) | ![ASG Activity History](screenshots/02-alb-autoscaling/06-asg-cloudwatch-scaleout-history.png) |

<details open>
  <summary><strong>7. Scaled-Out State: 3 Healthy EC2 Instances Across 3 Availability Zones</strong></summary>
  <br/>
  <img src="screenshots/02-alb-autoscaling/07-ec2-three-az-scaled-out.png" alt="Three running EC2 instances across eu-west-3a, eu-west-3b, and eu-west-3c after Auto Scaling" width="100%" />
</details>

---

## 📸 Module 03 — Amazon EFS Persistent NFSv4 Storage (`ap-southeast-1`)

- **File System:** Regional Amazon EFS `fs-0b6474e6713a3d6b0` with Mount Target `172.31.29.98` in `ap-southeast-1b`
- **Firewall Posture:** Security Group allowing inbound TCP `2049` (NFS) and TCP `22` (SSH)
- **Persistence:** Configured `/etc/fstab` entry (`172.31.29.98:/ /mnt nfs4 defaults 0 0`) via [scripts/mount-efs.sh](scripts/mount-efs.sh) and verified with `mount -a`, `df -hT`, `mkdir data{1..20}`, and `findmnt /mnt`.

| 1. EFS Mount Target (`Available`) | 2. EC2 `EFS-demo-server` Instance |
|---|---|
| ![EFS Mount Target](screenshots/03-efs-storage/01-efs-mount-target-available.png) | ![EFS Demo Server](screenshots/03-efs-storage/02-ec2-efs-demo-server.png) |

| 3. Security Group (`TCP 2049` & `22`) | 4. `/etc/fstab` `nfs4` Persistent Entry |
|---|---|
| ![Security Group Rules](screenshots/03-efs-storage/03-security-group-nfs-2049.png) | ![fstab NFS4 Entry](screenshots/03-efs-storage/04-etc-fstab-nfs4-mount.png) |

| 5. `mount -a` & `data{1..20}` Test | 6. `df -hT` & `findmnt /mnt` Verification |
|---|---|
| ![Mount and Directory Test](screenshots/03-efs-storage/05-mount-and-directory-test.png) | ![findmnt Verification](screenshots/03-efs-storage/06-findmnt-nfs4-verification.png) |

---

## 📄 License

Licensed under the [MIT License](LICENSE) — Copyright (c) 2026 Shubham Shinde.
