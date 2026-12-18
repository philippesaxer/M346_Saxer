# Webserver mit fester privater IP .10 und SG-Web
resource "aws_instance" "web" {
  ami                         = "ami-0389f259f4c545f2e"
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.kn04.id
  private_ip                  = "172.31.101.10"
  vpc_security_group_ids      = [aws_security_group.web.id]
  user_data                   = file("${path.module}/cloud-init-web.yaml")
  user_data_replace_on_change = true

  tags = {
    Name = "web"
  }
}

# Interne Instanz (Datenbank) mit fester privater IP .20 und SG-Intern
resource "aws_instance" "intern" {
  ami                         = "ami-0389f259f4c545f2e"
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.kn04.id
  private_ip                  = "172.31.101.20"
  vpc_security_group_ids      = [aws_security_group.intern.id]
  user_data                   = file("${path.module}/cloud-init-intern.yaml")
  user_data_replace_on_change = true

  tags = {
    Name = "intern"
  }
}

# Statische Elastic IP für den Webserver
resource "aws_eip" "web" {
  instance = aws_instance.web.id
  domain   = "vpc"

  tags = {
    Name = "IP-Web-KN06"
  }
}