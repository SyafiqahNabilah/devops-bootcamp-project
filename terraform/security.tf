# we will create a VPC with 2 subnets, 2 route tables, an internet gateway, and a NAT gateway. The public subnet will host the web server and the private subnet will host the ansible controller and monitoring server.
# 1. Public Security Group
resource "aws_security_group" "public_sg" {
  name        = "devops-public-sg"
  description = "Allow HTTP, Node Exporter, and SSH"
  vpc_id      = module.vpc.vpc_id

  # Port 80 from anywhere
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Port 9100 from monitoring server (10.0.0.136) - for Prometheus
  ingress {
    from_port   = 9100
    to_port     = 9100
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.136/32"]
  }

  # Port 22 from EICE (for your laptop)
  ingress {
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.eice_sg.id]
  }

  # Port 22 from VPC (for Ansible Controller)
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/24"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "devops-public-sg"
  }
}

# 2. Private Security Group
resource "aws_security_group" "private_sg" {
  name        = "devops-private-sg"
  description = "Allow SSH from VPC only"
  vpc_id      = module.vpc.vpc_id

  # Port 22 from EICE (for your laptop)
  ingress {
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.eice_sg.id]
  }

  # Port 22 from VPC (for Ansible Controller)
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/24"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "devops-private-sg"
  }
}

//create instance to assign specific IP addresses also - allowing SSH into Ansible Controller later
# Get the latest Amazon Linux 2 AMI
data "aws_ami" "amazon_linux_2" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["amzn2-ami-hvm-*-x86_64-gp2"]
  }
}

# 1. Web Server (Public)
resource "aws_instance" "web_server" {
  ami                         = data.aws_ami.amazon_linux_2.id
  instance_type               = "t3.micro"
  subnet_id                   = module.vpc.public_subnets[0]
  private_ip                  = "10.0.0.5"
  vpc_security_group_ids      = [aws_security_group.public_sg.id]
  associate_public_ip_address = true

  tags = {
    Name = "web-server"
  }
}

# Attach Elastic IP to Web Server
resource "aws_eip" "web_eip" {
  instance = aws_instance.web_server.id
  domain   = "vpc"
}

# 2. Ansible Controller (Private)
resource "aws_instance" "ansible_controller" {
  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = "t3.micro"
  subnet_id              = module.vpc.private_subnets[0]
  private_ip             = "10.0.0.135"
  vpc_security_group_ids = [aws_security_group.private_sg.id]

  tags = {
    Name = "ansible-controller"
  }
}

# 3. Monitoring Server (Private)
resource "aws_instance" "monitoring_server" {
  ami                    = data.aws_ami.amazon_linux_2.id
  instance_type          = "t3.micro"
  subnet_id              = module.vpc.private_subnets[0]
  private_ip             = "10.0.0.136"
  vpc_security_group_ids = [aws_security_group.private_sg.id]

  tags = {
    Name = "monitoring-server"
  }
}