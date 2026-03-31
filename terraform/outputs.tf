# ALB
output "alb_dns_name" {
  description = "ALB DNS 이름"
  value       = aws_lb.app.dns_name
}

# EC2
output "ec2_instance_id" {
  description = "EC2 인스턴스 ID"
  value       = aws_instance.app.id
}

output "ec2_public_ip" {
  description = "EC2 퍼블릭 IP"
  value       = aws_instance.app.public_ip
}

# RDS
output "rds_endpoint" {
  description = "RDS 엔드포인트"
  value       = aws_db_instance.mysql.endpoint
}
