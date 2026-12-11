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

# 6. Create an inline policy for S3 access (required for Ansible SSM connection plugin)
resource "aws_iam_role_policy" "ssm_s3_policy" {
  name = "ssm-s3-policy"
  role = aws_iam_role.ec2_ssm_ecr_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetBucketLocation",
          "s3:ListBucket"
        ]
        Resource = "arn:aws:s3:::devops-bootcamp-terraform-syafiqah"
      },
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:DeleteObject"
        ]
        Resource = "arn:aws:s3:::devops-bootcamp-terraform-syafiqah/*"
      }
    ]
  })
}

# 7. Allow the Controller to start SSM sessions (Required for Ansible SSM connection)
resource "aws_iam_role_policy" "ssm_session_policy" {
  name = "ssm-session-policy"
  role = aws_iam_role.ec2_ssm_ecr_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "ssm:StartSession",
          "ssm:TerminateSession",
          "ssm:ResumeSession"
        ]
        Resource = [
          "arn:aws:ec2:ap-southeast-1:824090261131:instance/*",
          "arn:aws:ssm:ap-southeast-1::document/AWS-StartSSHSession",
          "arn:aws:ssm:ap-southeast-1:824090261131:document/SSM-SessionManagerRunShell"
        ]
      }
    ]
  })
}

# 8. Allow EC2 to read the Cloudflare Tunnel Token from SSM
resource "aws_iam_role_policy" "ssm_parameter_read_policy" {
  name = "ssm-parameter-read-policy"
  role = aws_iam_role.ec2_ssm_ecr_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "ssm:GetParameter"
        Resource = "arn:aws:ssm:ap-southeast-1:824090261131:parameter/devops-bootcamp-2026/tunnel-token"
      }
    ]
  })
}