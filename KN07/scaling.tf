# Hält die durchschnittliche CPU der Flotte bei 50 %
resource "aws_autoscaling_policy" "cpu" {
  name                   = "kn07-cpu-50"
  autoscaling_group_name = aws_autoscaling_group.app.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    target_value = 50

    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }
  }
}
