# =============================================================================
# AWS OpenSearch Service — 보험 약관 벡터 검색 (RAG)
# =============================================================================
# - 퍼블릭 엔드포인트 (로컬 업로드 + EC2 FastAPI 모두 접근 가능)
# - Fine-grained access control (master user/password 인증)
# - KNN 플러그인 활성화 (4096차원 벡터 검색)
# =============================================================================

resource "aws_opensearch_domain" "main" {
  domain_name    = "${var.project_name}-opensearch"
  engine_version = "OpenSearch_2.11"

  cluster_config {
    instance_type  = var.opensearch_instance_type
    instance_count = 1
  }

  ebs_options {
    ebs_enabled = true
    volume_type = "gp3"
    volume_size = var.opensearch_volume_size
  }

  advanced_security_options {
    enabled                        = true
    anonymous_auth_enabled         = false
    internal_user_database_enabled = true

    master_user_options {
      master_user_name     = var.opensearch_master_user
      master_user_password = var.opensearch_master_password
    }
  }

  encrypt_at_rest {
    enabled = true
  }

  node_to_node_encryption {
    enabled = true
  }

  domain_endpoint_options {
    enforce_https       = true
    tls_security_policy = "Policy-Min-TLS-1-2-2019-07"
  }

  # Fine-grained access control 사용 시 broad policy 필요
  access_policies = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect    = "Allow"
        Principal = { AWS = "*" }
        Action    = "es:*"
        Resource  = "arn:aws:es:${var.aws_region}:*:domain/${var.project_name}-opensearch/*"
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-opensearch"
  }
}
