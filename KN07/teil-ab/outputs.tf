# Adresse der App
output "public_ip" {
  value = aws_instance.app.public_ip
}
