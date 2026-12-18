# Elastic IP vom Webserver ausgeben
output "elastic_ip_web" {
  description = "Elastic IP Web"
  value       = aws_eip.web.public_ip
}

# Private IP vom Webserver ausgeben
output "private_ip_web" {
  description = "Private IP Web"
  value       = aws_instance.web.private_ip
}

# Private IP von Intern ausgeben
output "private_ip_intern" {
  description = "Private IP Intern"
  value       = aws_instance.intern.private_ip
}