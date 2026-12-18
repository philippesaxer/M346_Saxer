# Instanz für die Speicher-Experimente (Ubuntu 26.04)
resource "aws_instance" "speicher" {
  ami           = "ami-0389f259f4c545f2e"
  instance_type = "t3.micro"
  # AZ fix, damit die Instanz nach einem Replace wieder beim Volume landet
  availability_zone      = "us-east-1a"
  vpc_security_group_ids = [aws_security_group.speicher.id]
  # Rolle für den S3-Zugriff ohne Credentials auf der Instanz
  iam_instance_profile        = "LabInstanceProfile"
  user_data                   = file("${path.module}/cloud-init.yaml")
  user_data_replace_on_change = true

  tags = {
    Name = "KN05-Speicher"
  }
}
