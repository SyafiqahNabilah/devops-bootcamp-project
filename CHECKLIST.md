# DevOps Final Project Checklist

## Phase 0: Foundation & CI/CD (The Medium)
- [ ] **Repo Setup**: Public GitHub repo with `app/`, `terraform/`, `ansible/`, `README.md`.
      *(Trigger: `chore: initial project structure`)*
- [ ] **GitHub Pages**: Deploy README as landing page via GitHub Actions.
      *(Trigger: `ci: setup github pages deployment`)*
- [ ] **Terraform Pipeline**: Create `.github/workflows/terraform.yml` for `fmt`, `validate`, `plan`.
      *(Trigger: `ci(github): add terraform pipeline`)*
- [ ] **Deploy Pipeline**: Create `.github/workflows/deploy.yml` to build Docker, push ECR, run Ansible.
      *(Trigger: `ci(github): add build and deploy pipeline`)*

## Phase 1: Infrastructure Provisioning (30%)
*(Follow Appendix A Order)*
- [ ] **Backend S3 (5%)**: S3 bucket + backend config.
      *(Trigger: `feat(terraform): setup s3 backend config`)*
- [ ] **VPC & Networking (10%)**: VPC, 2 Subnets, 2 Route Tables, IGW, NAT.
      *(Trigger: `feat(terraform): provision vpc and networking`)*
- [ ] **Security Groups (5%)**: Public SG (80, 9100, 22), Private SG (22).
      *(Trigger: `feat(terraform): configure security groups`)*
- [ ] **EC2 Servers (10%)**: Web + EIP, Ansible Controller, Monitoring Server.
      *(Trigger: `feat(terraform): provision ec2 instances and eip`)*

## Phase 2: Configuration Management (25%)
- [ ] **Ansible Controller (5%)**: Setup inventory, run config from controller.
      *(Trigger: `feat(ansible): setup controller and inventory`)*
- [ ] **Docker Role (5%)**: Install Docker via `geerlingguy.docker`.
      *(Trigger: `feat(ansible): install docker using galaxy role`)*
- [ ] **App Container (5%)**: Write multi-stage Dockerfile.
      *(Trigger: `feat(docker): add multi-stage dockerfile`)*
- [ ] **Push to ECR (5%)**: Build & push image to private ECR.
      *(Trigger: `feat(docker): push image to ecr`)*
- [ ] **Idempotency (5%)**: Ensure playbooks can be run multiple times safely.
      *(Trigger: `refactor(ansible): ensure playbook idempotency`)*

## Phase 3: Monitoring & Domain (35%)
- [ ] **Prometheus (8%)**: Deploy via Docker Compose, bind mount config, scrape port 9100.
      *(Trigger: `feat(monitoring): deploy prometheus with bind mount`)*
- [ ] **Grafana Dashboard (8%)**: Deploy via Compose (named volume), connect to Prometheus.
      *(Trigger: `feat(monitoring): deploy grafana with named volume`)*
- [ ] **Web Server Metrics (4%)**: Ensure CPU, Mem, Disk are graphed.
      *(Trigger: `feat(monitoring): add grafana dashboard for metrics`)*
- [ ] **Domain Routing (5%)**: Cloudflare DNS to Elastic IP (`web.infratify.com`).
      *(Trigger: `feat(cloudflare): setup dns for web server`)*
- [ ] **Cloudflare Tunnel (7%)**: Tunnel for `monitoring.infratify.com` (Flexible SSL).
      *(Trigger: `feat(cloudflare): setup tunnel for monitoring server`)*
- [ ] **Secure Access (3%)**: Monitoring server has NO public inbound ports.
      *(Trigger: `feat(security): lock down monitoring server ports`)*

## Phase 4: Documentation (10% - Mandatory to Pass)
- [ ] **3 Required URLs**: App URL, Monitoring URL, Repo URL clearly documented.
      *(Trigger: `docs: add required urls to readme`)*
- [ ] **Structured Explanation**: Step-by-step guide & screenshots for criteria 3.
      *(Trigger: `docs: add step-by-step guide and screenshots`)*
- [ ] **Grafana Login Creds**: Provide login for the evaluator.
      *(Trigger: `docs: add grafana login credentials`)*

## 🌟 Phase 5: Bonus Points (+22%)
- [ ] **IaC Full Coverage (+3%)**: Terraform manages EVERYTHING.
      *(Trigger: `feat(terraform): achieve full iac coverage`)*
- [ ] **CI/CD Push to ECR (+3%)**: Pipeline pushes image automatically.
      *(Trigger: `ci: automate ecr push`)*
- [ ] **CI/CD Deploy to Web (+4%)**: Pipeline deploys to web server automatically.
      *(Trigger: `ci: automate deploy to web server`)*
- [ ] **CI/CD Code Formatting (+2%)**: Run `terraform fmt` in pipeline.
      *(Trigger: `ci: add code formatting checks`)*
- [ ] **GH Plan Gate on PR (+3%)**: GitHub Action comments Terraform plan on Pull Requests.
      *(Trigger: `ci: add terraform plan gate on pr`)*
- [ ] **GH Pages Custom Domain (+2%)**: Point a custom domain to your GitHub Pages.
      *(Trigger: `ci: configure custom domain for github pages`)*
- [ ] **AWS Ansible No Port 22 (+3%)**: Use AWS Systems Manager (SSM) instead of SSH.
      *(Trigger: `feat(ansible): use aws ssm instead of ssh`)*
- [ ] **AWS IAM Least Privilege (+2%)**: Strict IAM roles per server.
      *(Trigger: `feat(aws): implement least privilege iam roles`)*

