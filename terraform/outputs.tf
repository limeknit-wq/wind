# ALB
output "alb_dns_name" {
  description = "ALB DNS 이름"
  value       = aws_lb.app.dns_name
}

# VPC
output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

# EC2 (메인 서버 - 직접 배포용)
output "ec2_v2_instance_id" {
  description = "EC2 v2 인스턴스 ID"
  value       = aws_instance.app_v2.id
}

output "ec2_v2_elastic_ip" {
  description = "EC2 v2 Elastic IP (고정)"
  value       = aws_eip.ec2_v2.public_ip
}

# Vector DB
output "vector_db_spot_instance_id" {
  description = "Vector DB 스팟 인스턴스 ID"
  value       = aws_spot_instance_request.vector_db.spot_instance_id
}

# RDS
output "rds_mssql_endpoint" {
  description = "RDS MSSQL 엔드포인트"
  value       = aws_db_instance.mssql.endpoint
}

# Route 53
output "route53_nameservers" {
  description = "가비아에 설정할 네임서버 목록"
  value       = aws_route53_zone.main.name_servers
}

# CloudFront
output "cloudfront_distribution_id" {
  description = "CloudFront 배포 ID (GitHub Actions에서 사용)"
  value       = aws_cloudfront_distribution.front.id
}

output "cloudfront_domain_name" {
  description = "CloudFront 도메인"
  value       = aws_cloudfront_distribution.front.domain_name
}

# OpenSearch
output "opensearch_endpoint" {
  description = "OpenSearch 엔드포인트 (https://)"
  value       = "https://${aws_opensearch_domain.main.endpoint}"
}

output "opensearch_dashboard_url" {
  description = "OpenSearch Dashboard URL"
  value       = "https://${aws_opensearch_domain.main.dashboard_endpoint}"
}
