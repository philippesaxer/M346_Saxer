terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_security_group" "web_sg" {
  name        = "KN03-Web-SG-Philippe"
  description = "Erlaubt SSH (22) und HTTP (80) eingehend sowie allen Traffic ausgehend"

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "All outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "KN03-Web-SG-Philippe"
  }
}

resource "aws_instance" "app_server" {
  ami                    = "ami-0389f259f4c545f2e" 
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.web_sg.id]
  user_data              = file("cloud-init-template.yaml")
  user_data_replace_on_change = true
  tags = {
    Name = "KN03-Instance-Philippe-v2"
  }
}

output "instance_public_ip" {
  description = "Oeffentliche IPv4-Adresse der Instanz"
  value       = aws_instance.app_server.public_ip
}