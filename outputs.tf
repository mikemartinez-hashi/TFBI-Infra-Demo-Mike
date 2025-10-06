output "garfana_link" {
  value = "http://${aws_instance.tfbi_server.public_ip}:3000"
}

output "ssh_login_command" {
  value = "ssh -i ~/.ssh/${var.key_name}.pem ec2-user@${aws_instance.tfbi_server.public_ip}"
}

output "instance_type" {
  value = "The instance type is: ${aws_instance.tfbi_server.instance_type}"
}
  
