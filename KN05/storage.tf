# Separates Volume für Daten, überlebt das Ersetzen der Instanz
resource "aws_ebs_volume" "daten" {
  availability_zone = aws_instance.speicher.availability_zone # muss zur Instanz passen
  size              = 5
  type              = "gp3"

  tags = {
    Name = "KN05-Daten"
  }
}

# Volume an die Instanz anhängen
resource "aws_volume_attachment" "daten" {
  device_name = "/dev/sdf"
  volume_id   = aws_ebs_volume.daten.id
  instance_id = aws_instance.speicher.id
}

# Bucket wurde von Hand erstellt, hier nur gelesen (Einschränkung im Learner Lab)
data "aws_s3_bucket" "backup" {
  bucket = "kn05-philippe-41127"
}
