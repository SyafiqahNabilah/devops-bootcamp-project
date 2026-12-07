# 1. Define the Assume Role Policy for EC2
data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
    actions = ["sts:AssumeRole"]
  }
}

# 2. Create the IAM Role
resource "aws_iam_role" "ec2_ssm_ecr_role" {
  name               = "devops-bootcamp-ec2-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = { Name = "devops-bootcamp-ec2-role" }
}

# 3. Attach SSM Policy (For Port 22-less management)
resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.ec2_ssm_ecr_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# 4. Attach ECR Read-Only Policy (To pull the Docker image)
resource "aws_iam_role_policy_attachment" "ecr_read" {
  role       = aws_iam_role.ec2_ssm_ecr_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

# 5. Create the Instance Profile
resource "aws_iam_instance_profile" "ec2_profile" {
  name = "devops-bootcamp-ec2-profile"
  role = aws_iam_role.ec2_ssm_ecr_role.name

  depends_on = [
    aws_iam_role_policy_attachment.ssm_core,
    aws_iam_role_policy_attachment.ecr_read
  ]

  tags = { Name = "devops-bootcamp-ec2-profile" }
}