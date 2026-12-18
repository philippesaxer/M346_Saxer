# Öffentliche IP für den SSH-Login
output "public_ip" {
  description = "Public IP der Instanz"
  value       = aws_instance.speicher.public_ip
}

# Name des S3-Buckets
output "bucket" {
  description = "S3-Bucket für das Backup"
  value       = data.aws_s3_bucket.backup.id
}
