# =============================================================================
# Vector DB (Python FastAPI) — 보험 약관 RAG API
# =============================================================================
# rag.sbt-root.com → 기존 ALB → 이 타겟그룹(8000) → EC2 Spot
# 기존 Spring Boot(8080) 와 ALB 를 공유하며, host 기반 리스너 규칙으로 분리.
# =============================================================================

# ----- 보안그룹 -----

resource "aws_security_group" "vector_db" {
  name        = "${var.project_name}-sg-vector-db"
  description = "${var.project_name}-sg-vector-db"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description     = "FastAPI from ALB"
    from_port       = 8000
    to_port         = 8000
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-sg-vector-db"
  }
}

# ----- EC2 스팟 인스턴스 -----

resource "aws_spot_instance_request" "vector_db" {
  ami                         = var.ec2_ami
  instance_type               = var.vector_db_instance_type
  key_name                    = var.ec2_key_name
  subnet_id                   = var.public_subnet_ids[1] # 2c 서브넷
  vpc_security_group_ids      = [aws_security_group.vector_db.id]
  iam_instance_profile        = aws_iam_instance_profile.ec2.name
  associate_public_ip_address = true

  # 스팟 설정
  spot_type                      = "persistent"
  instance_interruption_behavior = "stop"
  wait_for_fulfillment           = true

  user_data = base64encode(<<-EOF
    #!/bin/bash
    yum update -y

    # Python 3.11 + pip
    yum install -y python3.11 python3.11-pip git

    # 앱 디렉토리 생성
    mkdir -p /home/ec2-user/vector_db
    chown ec2-user:ec2-user /home/ec2-user/vector_db

    # systemd 서비스 등록 (코드 배포 후 자동 시작)
    cat > /etc/systemd/system/vector-db.service <<'SVC'
    [Unit]
    Description=Vector DB FastAPI
    After=network.target

    [Service]
    Type=simple
    User=ec2-user
    WorkingDirectory=/home/ec2-user/vector_db
    EnvironmentFile=/home/ec2-user/vector_db/.env
    ExecStart=/usr/bin/python3.11 -m uvicorn api:app --host 0.0.0.0 --port 8000 --workers 2
    Restart=always
    RestartSec=5

    [Install]
    WantedBy=multi-user.target
    SVC

    systemctl daemon-reload
    systemctl enable vector-db
    EOF
  )

  tags = {
    Name = "${var.project_name}-vector-db-spot-request"
  }

  lifecycle {
    ignore_changes = [ami, user_data]
  }
}

# 스팟 인스턴스에 태그 전파
resource "aws_ec2_tag" "vector_db_name" {
  resource_id = aws_spot_instance_request.vector_db.spot_instance_id
  key         = "Name"
  value       = "${var.project_name}-vector-db"
}

# ----- ALB 타겟그룹 (포트 8000) -----

resource "aws_lb_target_group" "vector_db" {
  name     = "${var.project_name}-tg-8000"
  port     = 8000
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  deregistration_delay = 30

  health_check {
    enabled             = true
    path                = "/docs"
    port                = "8000"
    protocol            = "HTTP"
    healthy_threshold   = 2
    unhealthy_threshold = 3
    timeout             = 5
    interval            = 30
    matcher             = "200"
  }

  tags = {
    Name = "${var.project_name}-tg-8000"
  }
}

# 스팟 인스턴스를 타겟그룹에 등록
resource "aws_lb_target_group_attachment" "vector_db" {
  target_group_arn = aws_lb_target_group.vector_db.arn
  target_id        = aws_spot_instance_request.vector_db.spot_instance_id
  port             = 8000
}

# ----- ALB 리스너 규칙 (host 기반 라우팅) -----
# rag.sbt-root.com → vector_db 타겟그룹
# 그 외 → 기존 Spring Boot 타겟그룹 (default action)

resource "aws_lb_listener_rule" "vector_db_https" {
  listener_arn = aws_lb_listener.https.arn
  priority     = 10

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.vector_db.arn
  }

  condition {
    host_header {
      values = ["rag.${var.domain_name}"]
    }
  }
}

resource "aws_lb_listener_rule" "vector_db_http" {
  listener_arn = aws_lb_listener.http.arn
  priority     = 10

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.vector_db.arn
  }

  condition {
    host_header {
      values = ["rag.${var.domain_name}"]
    }
  }
}

# ----- Route 53 -----
# rag.sbt-root.com → ALB (기존 ALB 재활용)

resource "aws_route53_record" "rag_api" {
  zone_id = aws_route53_zone.main.zone_id
  name    = "rag.${var.domain_name}"
  type    = "A"

  alias {
    name                   = aws_lb.app.dns_name
    zone_id                = aws_lb.app.zone_id
    evaluate_target_health = true
  }
}
