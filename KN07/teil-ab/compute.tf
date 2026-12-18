# Stand von Teil A und B: einzelne Instanz, in Teil C durch die Flotte ersetzt
# Einzelne Instanz mit der App
resource "aws_instance" "app" {
  ami                    = "ami-0389f259f4c545f2e" # Ubuntu 26.04
  instance_type          = "t3.small"
  subnet_id              = sort(data.aws_subnets.default.ids)[0]
  vpc_security_group_ids = [aws_security_group.web.id]

  # Root-Disk vergrössert (Teil B)
  root_block_device {
    volume_size = 20
  }

  # Platzhalter im cloud-init mit den Atlas-Werten füllen
  user_data = templatefile("${path.module}/cloud-init-web.yaml", {
    atlas_url      = var.atlas_url
    atlas_user     = var.atlas_user
    atlas_password = var.atlas_password
  })
  user_data_replace_on_change = true

  tags = {
    Name = "KN07-App"
  }
}
