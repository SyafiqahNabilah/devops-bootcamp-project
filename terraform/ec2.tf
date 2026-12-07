//create instance to assign specific IP addresses also - allowing SSH into Ansible Controller later
data "aws_ami" "my_ami" {
  most_recent = true
  owners      = ["099720109477"] //ubuntu id

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

# 1. Web Server (Public)
resource "aws_instance" "web_server" {
  ami                         = data.aws_ami.my_ami.id
  instance_type               = "t3.micro"
  subnet_id                   = module.vpc.public_subnets[0]
  private_ip                  = "10.0.0.5"
  vpc_security_group_ids      = [aws_security_group.public_sg.id]
  associate_public_ip_address = true
  iam_instance_profile        = aws_iam_instance_profile.ec2_profile.name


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
  ami                         = data.aws_ami.my_ami.id
  instance_type          = "t3.micro"
  subnet_id              = module.vpc.private_subnets[0]
  private_ip             = "10.0.0.135"
  vpc_security_group_ids = [aws_security_group.private_sg.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2_profile.name


  tags = {
    Name = "ansible-controller"
  }
}

# 3. Monitoring Server (Private)
resource "aws_instance" "monitoring_server" {
  ami                         = data.aws_ami.my_ami.id
  instance_type          = "t3.micro"
  subnet_id              = module.vpc.private_subnets[0]
  private_ip             = "10.0.0.136"
  vpc_security_group_ids = [aws_security_group.private_sg.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2_profile.name


  tags = {
    Name = "monitoring-server"
  }
}