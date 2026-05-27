output "dns_name" {
  description = "ALB DNS name"
  value       = "http://${aws_lb.main.dns_name}"
}

output "target_group_arn" {
  description = "ARN of the main app target group"
  value       = aws_lb_target_group.app.arn
}

output "auth_target_group_arn" {
  description = "ARN of the auth target group"
  value       = aws_lb_target_group.auth.arn
}

output "security_group_id" {
  description = "ALB security group ID"
  value       = aws_security_group.alb.id
}

output "alb_arn" {
  description = "ALB ARN"
  value       = aws_lb.main.arn
}

output "listener_arn" {
  description = "HTTP listener ARN"
  value       = aws_lb_listener.http.arn
}

output "service_token" {
  description = "Service token for X-Service-Token header"
  value       = random_password.service_token.result
  sensitive   = true
}
