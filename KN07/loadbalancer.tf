# Öffentlicher Load Balancer in zwei AZs
resource "aws_lb" "app" {
  name               = "kn07-lb"
  load_balancer_type = "application"
  security_groups    = [aws_security_group.lb.id]
  subnets            = data.aws_subnets.default.ids
}

# Ziele des Load Balancers, nur gesunde erhalten Anfragen
resource "aws_lb_target_group" "app" {
  name                 = "kn07-tg"
  port                 = 80
  protocol             = "HTTP"
  vpc_id               = data.aws_vpc.default.id
  deregistration_delay = 30

  health_check {
    path                = "/swagger/index.html" # antwortet auch, wenn Atlas ausfällt
    matcher             = "200"
    interval            = 15
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }
}

# Nimmt Port 80 an und leitet an die Target Group weiter
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.app.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}
