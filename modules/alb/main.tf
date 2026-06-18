resource "random_password" "service_token" {
  length  = 32
  special = false
}

resource "aws_security_group" "alb" {
  name        = "${var.project_name}-alb-sg"
  description = "Security group for ALB"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = var.tags
}

resource "aws_lb" "main" {
  name               = "${var.project_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = var.public_subnet_ids

  tags = var.tags
}

resource "aws_lb_target_group" "app" {
  name     = "${var.project_name}-tg"
  port     = var.node_port
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/health"
    port                = "traffic-port"
    protocol            = "HTTP"
    healthy_threshold   = 3
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200-499"
  }

  tags = var.tags
}

resource "aws_lb_target_group" "auth" {
  name     = "${var.project_name}-auth-tg"
  port     = var.auth_node_port
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  health_check {
    path                = "/health"
    port                = "traffic-port"
    protocol            = "HTTP"
    healthy_threshold   = 3
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200-499"
  }

  tags = var.tags
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "text/plain"
      message_body = "Forbidden"
      status_code  = "403"
    }
  }
}

resource "aws_lb_listener_rule" "auth_access" {
  listener_arn = aws_lb_listener.http.arn
  priority     = 90

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.auth.arn
  }

  condition {
    path_pattern {
      values = ["/users/*"]
    }
  }

  condition {
    http_header {
      http_header_name = "X-Service-Token"
      values           = [random_password.service_token.result]
    }
  }
}

resource "aws_lb_listener_rule" "api_access" {
  listener_arn = aws_lb_listener.http.arn
  priority     = 100

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }

  condition {
    http_header {
      http_header_name = "X-Service-Token"
      values           = [random_password.service_token.result]
    }
  }
}

resource "aws_vpc_security_group_ingress_rule" "alb_to_app_nodeport" {
  security_group_id            = var.node_security_group_id
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = var.node_port
  to_port                      = var.node_port
  ip_protocol                  = "tcp"
  description                  = "Allow ALB to reach the app NodePort"
}

resource "aws_vpc_security_group_ingress_rule" "alb_to_auth_nodeport" {
  security_group_id            = var.node_security_group_id
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = var.auth_node_port
  to_port                      = var.auth_node_port
  ip_protocol                  = "tcp"
  description                  = "Allow ALB to reach the auth NodePort"
}

resource "aws_autoscaling_attachment" "app" {
  count                  = length(var.autoscaling_group_names)
  autoscaling_group_name = var.autoscaling_group_names[count.index]
  lb_target_group_arn    = aws_lb_target_group.app.arn
}

resource "aws_autoscaling_attachment" "auth" {
  count                  = length(var.autoscaling_group_names)
  autoscaling_group_name = var.autoscaling_group_names[count.index]
  lb_target_group_arn    = aws_lb_target_group.auth.arn
}
