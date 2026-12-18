# Vorlage für jede neue Instanz
resource "aws_launch_template" "app" {
  name                   = "kn07-app"
  image_id               = "ami-0389f259f4c545f2e" # Ubuntu 26.04
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.web.id]

  # cloud-init mit den Atlas-Werten, für das Launch Template in Base64
  user_data = base64encode(templatefile("${path.module}/cloud-init-flotte.yaml", {
    atlas_url      = var.atlas_url
    atlas_user     = var.atlas_user
    atlas_password = var.atlas_password
  }))

  # CPU jede Minute messen, damit die Skalierung schneller reagiert
  monitoring {
    enabled = true
  }

  tag_specifications {
    resource_type = "instance"
    tags = {
      Name = "KN07-Flotte"
    }
  }
}

# Hält die Flotte auf 2 bis 5 Instanzen und ersetzt kranke
resource "aws_autoscaling_group" "app" {
  name                      = "kn07-asg"
  min_size                  = 2
  desired_capacity          = 2
  max_size                  = 5
  vpc_zone_identifier       = data.aws_subnets.default.ids
  target_group_arns         = [aws_lb_target_group.app.arn]
  health_check_type         = "ELB"
  health_check_grace_period = 300 # Zeit für die Installation

  launch_template {
    id      = aws_launch_template.app.id
    version = aws_launch_template.app.latest_version
  }
}
