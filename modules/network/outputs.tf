output "vpc_id" {
  value = aws_vpc.this.id
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id

  # Đảm bảo đã có đường ra internet trước khi tạo ALB / ECS
  depends_on = [aws_route_table_association.public]
}

output "private_subnet_ids" {
  value = aws_subnet.private[*].id
}
