resource "aws_ecr_repository" "app_repo" {
  name                 = "devops-bootcamp/final-project-syafiqah"
  image_tag_mutability = "MUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name = "devops-app-repo"
  }
}

