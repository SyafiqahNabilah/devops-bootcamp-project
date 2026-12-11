resource "local_file" "ansible_inventory" {
  content = templatefile("${path.module}/inventory.tftpl", {
    web_server_id        = aws_instance.web_server.id
    monitoring_server_id = aws_instance.monitoring_server.id
  })
  filename = "${path.module}/../ansible/inventory.ini"
}