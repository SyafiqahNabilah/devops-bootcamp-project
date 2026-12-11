# DevOps Final Project - Infratify

## 📖 Project Overview
This repository contains the complete Infrastructure as Code (IaC), configuration management, CI/CD pipelines, and monitoring stack for the DevOps Bootcamp Final Project.

The infrastructure is deployed in AWS Region `ap-southeast-1` (Singapore) using **Ubuntu 24.04** instances.

---

## 🔗 Mandatory URLs & Credentials

*   **Application URL**: [https://web.hey-syafiqah.my](https://web.hey-syafiqah.my)
*   **Monitoring URL**: [https://monitoring.hey-syafiqah.my](https://monitoring.hey-syafiqah.my)
*   **Repository URL**: [https://github.com/SyafiqahNabilah/devops-bootcamp-project](https://github.com/SyafiqahNabilah/devops-bootcamp-project)
*   **GitHub Pages URL**: [https://SyafiqahNabilah.github.io/devops-bootcamp-project/](https://SyafiqahNabilah.github.io/devops-bootcamp-project/)

**Grafana Login:**
*   **Username:** `admin`
*   **Password:** `admin` 

*   **Grafana Dashboard JSON**: The exported configuration is available at [grafana-dashboard.json](assets/grafana-dashboard.json) for reproducibility.

---

## 🏗️ Architecture & Tech Stack
*   **VPC**: `devops-vpc` (10.0.0.0/24) with public and private subnets.
*   **Compute**: 3 EC2 Instances (Web Server, Ansible Controller, Monitoring Server).
*   **Security**: EC2 Instance Connect Endpoint (EICE) for secure, keyless SSH access.
*   **Registry**: Amazon ECR for storing private Docker images.
*   **CI/CD**: GitHub Actions for automated Terraform deployment, Docker image building, and SSM-based Ansible deployment.
*   **Monitoring**: Prometheus and Grafana running via Docker Compose, exposed via Cloudflare Tunnel.

---

## 🔒 Connection & Security Methods
*   **Ansible Controller to Web/Monitoring Servers**: Uses **AWS Systems Manager (SSM)**. No SSH keys are used between the servers for deployment.
*   **Developer to Servers**: Uses **EC2 Instance Connect Endpoint (EICE)** for secure, keyless access from the laptop.
*   **Secrets Management**: Cloudflare Tunnel tokens are securely fetched from **AWS SSM Parameter Store** during Ansible execution (`SecureString`).
*   *Note on Security Groups*: Port 22 is open in the Security Groups for `10.0.0.0/24` to fulfill the Infrastructure Rubric (Slide 4), but it is **not used** for deployment since Ansible uses SSM.

---

## 🚀 How to Rebuild Everything from Scratch
*(Use this guide if the infrastructure was destroyed to save AWS costs).*

### Step 1: Provision Infrastructure
On your local machine (Mac), navigate to the `terraform` folder and run:
```bash
cd terraform
terraform init
terraform apply -auto-approve
```
*Note: This creates the VPC, EC2 instances, ECR repo, and EICE endpoint.*

### Step 2: Connect to Ansible Controller & Setup
1. Connect to the Ansible Controller via EICE:
   ```bash
   aws ec2-instance-connect ssh --instance-id <instance-id> --connection-type eice --os-user ubuntu
   ```
2. Generate a new SSH key on the controller:
   ```bash
   ssh-keygen -t rsa -b 2048 -f ~/.ssh/id_rsa -N ""
   ```
3. Copy the public key to the Web and Monitoring servers. *(Note: You must do this manually via EICE because Ubuntu blocks password logins)*.
    * Open a new terminal, connect to the Web Server via EICE.
    * Paste the controller's public key (`cat ~/.ssh/id_rsa.pub`) into `~/.ssh/authorized_keys`. echo "PASTE_YOUR_KEY_HERE" >> ~/.ssh/authorized_keys

    * Run `chmod 700 ~/.ssh && chmod 600 ~/.ssh/authorized_keys`.
    * Repeat for the Monitoring Server.

### Step 3: Install Ansible & Clone Repo on Controller
On the Ansible Controller:
```bash
sudo apt update && sudo apt install -y ansible git
git clone https://github.com/SyafiqahNabilah/devops-bootcamp-project.git
cd devops-bootcamp-project/ansible
ansible-galaxy install -r requirements.yml
```

### Step 4: Configure Servers (Install Docker)
```bash
ansible-playbook -i inventory.ini playbooks/install-docker.yml
```

### Step 5: Deploy Application & Monitoring
```bash
# Deploy the app to the web server
ansible-playbook -i inventory.ini playbooks/deploy-app.yml

# Deploy Prometheus & Grafana to the monitoring server
ansible-playbook -i inventory.ini playbooks/deploy-monitoring.yml -e "cloudflare_tunnel_token=eyJhIjoi...YOUR_ACTUAL_TOKEN..."
```

### Step 6: Access Grafana
Because the monitoring server is in a private subnet, use SSH local port forwarding from your Mac:
```bash
aws ec2-instance-connect ssh --instance-id <monitoring-server-instance-id> --connection-type eice --os-user ubuntu --local-forwarding 3000:localhost:3000
```
Then open your browser to `http://localhost:3000` (admin/admin). The Prometheus data source is configured to `http://prometheus:9090`.

---
📸 Screenshots (Proof of Work)

1. CI/CD Pipeline Success
   Push Image to ECR
![img.png](assets/img.png)
Ansible deploy
![img_1.png](assets/img_1.png)
2. Application Live on Cloudflare Domain
screenshot of web.hey-syafiqah.my
![img_2.png](assets/img_2.png)
3. Grafana Dashboard Metrics
![img_3.png](assets/img_3.png)
4. Cloudflare Tunnel Active
![img_4.png](assets/img_4.png)
5. Ansible via AWS SSM (No Port 22)
(Screenshot showing ansible all -i inventory.ini -m ping succeeding via SSM)
![img_5.png](assets/img_5.png)