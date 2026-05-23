# ALB 보안그룹
resource "aws_security_group" "alb" {
  name        = "${var.project_name}-sg-alb"
  description = "${var.project_name}-sg-alb"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = [
      "1.218.91.226/32",
      "1.218.149.165/32",
      "58.79.65.217/32",
      "59.18.238.70/32",
      "112.186.17.78/32",
      "121.172.237.106/32",
      "183.99.198.208/32",
      "183.101.148.8/32",
      "211.48.66.52/32",
      "211.234.200.242/32",
      "211.234.201.206/32",
      "211.234.226.84/32",
      "219.240.9.131/32",
    ]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [
      "1.218.91.226/32",
      "1.218.149.165/32",
      "58.79.65.217/32",
      "59.18.238.70/32",
      "112.186.17.78/32",
      "121.172.237.106/32",
      "183.99.198.208/32",
      "183.101.148.8/32",
      "211.48.66.52/32",
      "211.234.200.242/32",
      "211.234.201.206/32",
      "211.234.226.84/32",
      "219.240.9.131/32",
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

# EC2 퍼블릭 보안그룹 (EC2에 연결됨)
resource "aws_security_group" "ec2_public" {
  name        = "${var.project_name}-sg-public-ec2"
  description = "${var.project_name}-sg-public-ec2"
  vpc_id      = aws_vpc.main.id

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

  ingress {
    description = "Spring Boot from VPC"
    from_port   = 8080
    to_port     = 8080
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  ingress {
    description = "Spring Boot direct"
    from_port   = 8080
    to_port     = 8080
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
    Name = "${var.project_name}-sg-public-ec2"
  }
}

# EC2 보안그룹 (프라이빗용)
resource "aws_security_group" "ec2" {
  name        = "${var.project_name}-sg-ec2"
  description = "${var.project_name}-sg-ec2"
  vpc_id      = aws_vpc.main.id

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

# MSSQL RDS 보안그룹
resource "aws_security_group" "mssql_rds" {
  name        = "${var.project_name}-sg-mssql-rds"
  description = "MSSQL RDS Security Group"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "MSSQL from EC2"
    from_port       = 1433
    to_port         = 1433
    protocol        = "tcp"
    security_groups = [aws_security_group.ec2_public.id]
  }

  ingress {
    description = "MSSQL from allowed IPs"
    from_port   = 1433
    to_port     = 1433
    protocol    = "tcp"
    cidr_blocks = [
      "1.218.91.226/32",
      "1.218.91.227/32",
      "1.218.149.165/32",
      "58.79.65.217/32",
      "59.18.238.70/32",
      "112.186.17.78/32",
      "183.101.148.8/32",
      "211.48.66.52/32",
      "211.234.200.242/32",
      "211.234.201.206/32",
      "211.234.226.84/32",
      "219.240.9.131/32",
    ]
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
