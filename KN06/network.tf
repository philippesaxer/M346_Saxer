terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  # Region aus KN03
  region = "us-east-1"
}

# Bestehende Standard-VPC abfragen
data "aws_vpc" "default" {
  default = true
}

# Subnetz für Gruppe A
resource "aws_subnet" "kn04" {
  vpc_id                  = data.aws_vpc.default.id
  cidr_block              = "172.31.101.0/24"
  availability_zone       = "us-east-1a" # AZ fix, damit das DB-Volume später passt
  map_public_ip_on_launch = true

  tags = {
    Name = "Sub-KN06-A"
  }
}

# Security Group Web: SSH (22) und HTTP (80) von überall
resource "aws_security_group" "web" {
  name        = "web-kn06-a"
  description = "SSH und HTTP von ueberall"
  vpc_id      = data.aws_vpc.default.id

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

  # Alles nach draussen erlauben
  egress {
    description = "Alles raus"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "SG-Web-A"
  }
}

# Security Group Intern: SSH (22) von überall, Port 3306 nur von SG-Web
resource "aws_security_group" "intern" {
  name        = "intern-kn06-a"
  description = "SSH von ueberall, Port 3306 nur von SG-Web"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Nur SG-Web darf auf Port 3306
  ingress {
    description     = "Port 3306 nur von SG-Web"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.web.id]
  }

  # Alles nach draussen erlauben
  egress {
    description = "Alles raus"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "SG-Intern-A"
  }
}