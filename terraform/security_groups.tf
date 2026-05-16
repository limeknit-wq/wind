# ALB 보안그룹 (기존)
resource "aws_security_group" "alb" {
  name        = "${var.project_name}-sg-alb"
  description = "${var.project_name}-sg-alb"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [
      "112.186.17.78/32",
      "183.101.148.8/32",
      "59.18.238.70/32",
      "58.79.65.217/32",
    ]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [
      "112.186.17.78/32",
      "183.101.148.8/32",
      "59.18.238.70/32",
      "58.79.65.217/32",
    ]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-sg-alb"
  }
}

# EC2 퍼블릭 보안그룹 (기존 - EC2에 연결됨)
resource "aws_security_group" "ec2_public" {
  name        = "${var.project_name}-sg-public-ec2"
  description = "${var.project_name}-sg-public-ec2"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description     = "Spring Boot from ALB"
    from_port       = 8080
    to_port         = 8080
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
    Name = "${var.project_name}-sg-public-ec2"
  }
}

# EC2 보안그룹 (기존 - 프라이빗용)
resource "aws_security_group" "ec2" {
  name        = "${var.project_name}-sg-ec2"
  description = "${var.project_name}-sg-ec2"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description     = "Spring Boot from ALB"
    from_port       = 8080
    to_port         = 8080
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
    Name = "${var.project_name}-sg-ec2"
  }
}

# RDS 보안그룹 (기존)
resource "aws_security_group" "rds" {
  name        = "${var.project_name}-sg-rds"
  description = "${var.project_name}-sg-rds"
  vpc_id      = var.vpc_id

  ingress {
    description     = "MySQL from EC2"
    from_port       = 3306
    to_port         = 3306
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2.id]
  }

  ingress {
    description = "MySQL public"
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-sg-rds"
  }
}

# MSSQL RDS 보안그룹 (기존 import)
resource "aws_security_group" "mssql_rds" {
  name        = "${var.project_name}-sg-mssql-rds"
  description = "MSSQL RDS Security Group"
  vpc_id      = var.vpc_id

  ingress {
    description     = "MSSQL from EC2"
    from_port       = 1433
    to_port         = 1433
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2_public.id]
  }

  ingress {
    description = "MSSQL public"
    from_port   = 1433
    to_port     = 1433
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "${var.project_name}-sg-mssql-rds"
  }
}
