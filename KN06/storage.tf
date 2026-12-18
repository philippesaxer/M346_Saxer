# Daten-Volume für die DB-Instanz
resource "aws_ebs_volume" "daten" {
  availability_zone = aws_subnet.kn04.availability_zone # gleiche AZ wie das Subnetz
  size              = 5
  type              = "gp3"

  tags = {
    Name = "KN06-Daten"
  }
}

# Volume an die DB-Instanz anhängen
resource "aws_volume_attachment" "daten" {
  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.daten.id
  instance_id = aws_instance.intern.id
}
