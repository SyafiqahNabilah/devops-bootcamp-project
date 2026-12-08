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
  # ingress {
  #   from_port       = 22
  #   to_port         = 22
  #   protocol        = "tcp"
  #   security_groups = [aws_security_group.eice_sg.id]
  # }

  # Port 22 from VPC (for Ansible Controller)
  # ingress {
  #   from_port   = 22
  #   to_port     = 22
  #   protocol    = "tcp"
  #   cidr_blocks = ["10.0.0.0/24"]
  # }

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
  # ingress {
  #   from_port       = 22
  #   to_port         = 22
  #   protocol        = "tcp"
  #   security_groups = [aws_security_group.eice_sg.id]
  # }

  # Port 22 from VPC (for Ansible Controller)
  # ingress {
  #   from_port   = 22
  #   to_port     = 22
  #   protocol    = "tcp"
  #   cidr_blocks = ["10.0.0.0/24"]
  # }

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
