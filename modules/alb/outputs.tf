output "dns_name" {
  value = aws_lb.this.dns_name
}

output "target_group_arn" {
  value = aws_lb_target_group.this.arn

  # ECS service chỉ đăng ký được sau khi listener tồn tại
  depends_on = [aws_lb_listener.http]
}
