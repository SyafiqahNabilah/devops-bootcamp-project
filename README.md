# devops-bootcamp-project
# DevOps Final Project - Infratify

This repository contains the complete Infrastructure as Code (IaC), configuration management, and CI/CD pipelines for the DevOps Bootcamp Final Project.

## 🏗️ Architecture Overview
The infrastructure is deployed in AWS Region `ap-southeast-1` (Singapore) and consists of:
*   **VPC**: `devops-vpc` (10.0.0.0/24) with public and private subnets.
*   **Compute**: 3 EC2 Instances (Web Server, Ansible Controller, Monitoring Server).
*   **Security**: EC2 Instance Connect Endpoint (EICE) for secure, keyless SSH access.
*   **CI/CD**: GitHub Actions for automated Terraform deployment and (upcoming) Docker/Ansible deployment.

## 📂 Repository Structure
*   `.github/workflows/`: CI/CD pipelines (Terraform, Pages, Auto-Tick).
*   `terraform/`: Infrastructure as Code (VPC, EC2, Security Groups).
*   `ansible/`: Configuration management (Docker installation, App deployment).
*   `app/`: Application source code and Dockerfile (Coming soon).

---

## 🚀 Step-by-Step Implementation Guide

### Phase 0: Foundation & CI/CD
1.  **GitHub Repository**: Initialized a public repository with standard folder structure.
2.  **GitHub Pages**: Configured a GitHub Action (`pages.yml`) to deploy this README as a live webpage.
3.  **Automation**: Created an `update-checklist.yml` workflow that automatically ticks tasks in `CHECKLIST.md` based on commit messages.

### Phase 1: Infrastructure Provisioning (Terraform)
1.  **Backend Configuration**: Created an S3 bucket (`devops-bootcamp-terraform-<nama>`) to securely store Terraform state files remotely.
2.  **VPC & Networking**: Utilized the official `terraform-aws-modules/vpc/aws` module to provision:
    *   VPC (`10.0.0.0/24`)
    *   Public Subnet (`10.0.0.0/25`)
    *   Private Subnet (`10.0.0.128/25`)
    *   Internet Gateway & NAT Gateway
    *   Route Tables
3.  **Security Groups**:
    *   `devops-public-sg`: Allows HTTP (80) from anywhere, Node Exporter (9100) from monitoring server, and SSH (22) from VPC and EICE.
    *   `devops-private-sg`: Allows SSH (22) from VPC and EICE.
4.  **EC2 Instances**:
    *   **Web Server**: `10.0.0.5` (Public Subnet, Elastic IP attached).
    *   **Ansible Controller**: `10.0.0.135` (Private Subnet).
    *   **Monitoring Server**: `10.0.0.136` (Private Subnet).
5.  **Security Bonus (EICE)**: Implemented an **EC2 Instance Connect Endpoint** to securely access private instances without opening Port 22 to the public internet or requiring a Bastion Host.

### Phase 2: Configuration Management (Ansible)
1.  **Controller Setup**: Logged into the Ansible Controller via EICE.
2.  **SSH Trust**: Generated SSH keys on the controller and manually distributed the public key to the Web and Monitoring servers' `authorized_keys`.
3.  **Inventory**: Configured `inventory.ini` to target `10.0.0.5` and `10.0.0.136`.
4.  **Docker Installation**: Created an Ansible playbook to install Docker.
    *   *Note*: Encountered a CentOS repo issue with the `geerlingguy.docker` role. Solved by using direct `yum` tasks and removing the broken `docker-ce.repo` file.

---
## 🛠️ Verification & Testing
aws ec2-instance-connect ssh \
--instance-id i-0e2379a0a5556bc7d \
--connection-type eice \
--os-user ec2-user`
### Verify Infrastructure
```bash
cd terraform
terraform state list
terraform output
