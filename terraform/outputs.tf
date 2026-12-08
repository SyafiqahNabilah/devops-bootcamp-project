output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnet_id" {
  value = module.vpc.public_subnets[0]
}

output "private_subnet_id" {
  value = module.vpc.private_subnets[0]
}

output "ecr_repository_url" {
  value = aws_ecr_repository.app_repo.repository_url
}

output "instance_id_ansible_controller" {
  value = aws_instance.ansible_controller.id
}

output "instance_id_monitoring_server" {
  value = aws_instance.monitoring_server.id
}

output "instance_id_web_server" {
  value = aws_instance.web_server.id
}