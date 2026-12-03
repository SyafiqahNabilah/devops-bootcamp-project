# devops-bootcamp-project
This is public repo for devops bootcamp project 2026.

starting with structure of the project, we will be using terraform for infrastructure provisioning, ansible for configuration management, docker for containerization, and cloudflare for domain routing and secure access.

12 Dec 2026: terraform init without backend config will be used to initialize the terraform project, and then we will configure the backend with S3 bucket for state management.
![screenshot S3 backend config](./assets/ss_s3bucket.png)

Using EC2 instance Connect Endpoint to provide cleaner solution for private instances.

To connect to Ansible Controller (Private IP 10.0.0.135):
`aws ec2-instance-connect ssh \
--instance-id <Ansible-controller-instance-id> \
--connection-type eice \
--os-user ec2-user`

To connect to Web Server:
`aws ec2-instance-connect ssh \
--instance-id <web-server-instance-id> \
--connection-type eice \
--os-user ec2-user`