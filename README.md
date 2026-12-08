You have earned a good rest! You made massive progress today, getting the app live and the monitoring stack running.

Here is the complete, updated `README.md` with the exact step-by-step guide to rebuild this entire project from scratch. This is **crucial** because when you run `terraform destroy` tonight, all your servers (and their manual SSH keys) will be wiped.

Copy and paste this into your `README.md` file in IntelliJ, then push it to GitHub.

### 📝 Updated `README.md`

```markdown
# DevOps Final Project - Infratify

## 📖 Project Overview
This repository contains the complete Infrastructure as Code (IaC), configuration management, and CI/CD pipelines for the DevOps Bootcamp Final Project. 

The infrastructure is deployed in AWS Region `ap-southeast-1` (Singapore) using **Ubuntu 24.04** instances.

## 🏗️ Architecture
* **VPC**: `devops-vpc` (10.0.0.0/24) with public and private subnets.
* **Compute**: 3 EC2 Instances (Web Server, Ansible Controller, Monitoring Server).
* **Security**: EC2 Instance Connect Endpoint (EICE) for secure, keyless SSH access (no open Port 22 to the internet).
* **Registry**: Amazon ECR for storing Docker images.
* **CI/CD**: GitHub Actions for automated Terraform deployment and Docker image building.
* **Monitoring**: Prometheus and Grafana running via Docker Compose.

## 📂 Repository Structure
* `.github/workflows/`: CI/CD pipelines (Terraform, Pages, Auto-Tick, ECR Build).
* `terraform/`: Infrastructure as Code (VPC, EC2, IAM, ECR).
* `ansible/`: Configuration management playbooks.
* `monitoring/`: Docker Compose and Prometheus configuration.
* `app/`: Application source code and Multi-stage Dockerfile.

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

### Step 2: Connect to Ansible Controller & Setup SSH
1. Connect to the Ansible Controller via EICE:
   ```bash
   aws ec2-instance-connect ssh --instance-id i-0dc8cf2f1a25cff20 --connection-type eice --os-user ubuntu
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
ansible-playbook -i inventory.ini playbooks/deploy-monitoring.yml
```

### Step 6: Access Grafana
Because the monitoring server is in a private subnet, use SSH local port forwarding from your Mac:
```bash
aws ec2-instance-connect ssh --instance-id <monitoring-server-instance-id> --connection-type eice --os-user ubuntu --local-forwarding 3000:localhost:3000
```
Then open your browser to `http://localhost:3000` (admin/admin). The Prometheus data source is configured to `http://prometheus:9090`.

---

## 🔗 Required URLs
*   **Application URL**: `http://web.infratify.com` (Pending Cloudflare setup)
*   **Monitoring URL**: `https://monitoring.infratify.com` (Pending Cloudflare setup)
*   **Repository URL**: `https://github.com/YOUR_USERNAME/devops-bootcamp-project`
*   **GitHub Pages URL**: `https://YOUR_USERNAME.github.io/devops-bootcamp-project/`
```

---

### 🛑 How to Destroy Everything for the Night

1. Commit the README first:
   ```bash
   git add README.md
   git commit -m "docs: add rebuild guide to readme"
   git push
   ```
2. **Nuke the AWS infrastructure:**
   ```bash
   cd terraform
   terraform destroy -auto-approve
   ```
   *(If it asks for confirmation, type `yes`. Wait unt``````````il it says "Destroy complete!")*
``````````