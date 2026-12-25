output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.web.id
}

output "instance_public_ip" {
  description = "Public IP of the EC2 instance"
  value       = aws_instance.web.public_ip
}

output "website_url" {
  description = "URL of the web server"
  value       = "http://${aws_instance.web.public_dns}"
}

output "security_group_id" {
  description = "ID of the web security group"
  value       = aws_security_group.web.id
}
