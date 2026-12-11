resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/inventory.tftpl", {
    web_server_ip        = aws_instance.web_server.private_ip
    monitoring_server_ip = aws_instance.monitoring_server.private_ip
  })
  filename = "${path.module}/../ansible/inventory.ini"
}