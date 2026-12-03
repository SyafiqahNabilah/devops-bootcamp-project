# Security Group for the EIC Endpoint
resource "aws_security_group" "eice_sg" {
  name        = "devops-eice-sg"
  description = "Allow outbound SSH to target instances"
  vpc_id      = module.vpc.vpc_id

  # Allow outbound SSH traffic to the VPC's CIDR range
  egress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/24"]
  }

  tags = {
    Name = "devops-eice-sg"
  }
}

# The EC2 Instance Connect Endpoint
resource "aws_ec2_instance_connect_endpoint" "eice" {
  subnet_id          = module.vpc.public_subnets[0] # Place in a public subnet
  security_group_ids = [aws_security_group.eice_sg.id]
  preserve_client_ip = false

  tags = {
    Name = "devops-eice"
  }
}