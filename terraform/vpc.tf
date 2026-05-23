# =============================================================================
# VPC / 서브넷 / IGW / 라우트 테이블 / VPC Endpoint / RDS Subnet Group
# =============================================================================
# 기존에 콘솔에서 수동 생성된 리소스를 Terraform으로 관리하기 위해 정의.
# 최초 1회 `terraform apply` 시 import 블록으로 기존 리소스를 state에 가져옴.
# =============================================================================

# ----- Import 블록 (Terraform 1.5+) -----
# 최초 apply 후 import 블록은 삭제해도 됨 (state에 이미 반영)

import {
  to = aws_vpc.main
  id = "vpc-0a5911cb3719d594f"
}

import {
  to = aws_subnet.public_2a
  id = "subnet-0e3fb4bfb3f0a1ad2"
}

import {
  to = aws_subnet.public_2c
  id = "subnet-0cfe63b811e558a6f"
}

import {
  to = aws_subnet.private_2a
  id = "subnet-058a11468368fb62c"
}

import {
  to = aws_subnet.private_2c
  id = "subnet-053edf32c688d950d"
}

import {
  to = aws_internet_gateway.main
  id = "igw-09c15f4ce2377171c"
}

import {
  to = aws_route_table.public
  id = "rtb-030d7546637cb1298"
}

import {
  to = aws_route_table.private_2a
  id = "rtb-0d21fb12f453263fe"
}

import {
  to = aws_route_table.private_2c
  id = "rtb-00ba7a59506503dbe"
}

import {
  to = aws_route_table_association.public_2a
  id = "subnet-0e3fb4bfb3f0a1ad2/rtb-030d7546637cb1298"
}

import {
  to = aws_route_table_association.public_2c
  id = "subnet-0cfe63b811e558a6f/rtb-030d7546637cb1298"
}

import {
  to = aws_route_table_association.private_2a
  id = "subnet-058a11468368fb62c/rtb-0d21fb12f453263fe"
}

import {
  to = aws_route_table_association.private_2c
  id = "subnet-053edf32c688d950d/rtb-00ba7a59506503dbe"
}

import {
  to = aws_vpc_endpoint.s3
  id = "vpce-0d7f0a934927b950a"
}

import {
  to = aws_db_subnet_group.public
  id = "beta-rds-public-subnet-group"
}

import {
  to = aws_db_subnet_group.all
  id = "beta-rds-subnet-group"
}

# ----- VPC -----

resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "${var.project_name}-vpc"
  }
}

# ----- 서브넷 -----

resource "aws_subnet" "public_2a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "${var.aws_region}a"

  tags = {
    Name = "subnet-${var.project_name}-public-2a"
  }
}

resource "aws_subnet" "public_2c" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.2.0/24"
  availability_zone = "${var.aws_region}c"

  tags = {
    Name = "subnet-${var.project_name}-public-2c"
  }
}

resource "aws_subnet" "private_2a" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.11.0/24"
  availability_zone = "${var.aws_region}a"

  tags = {
    Name = "subnet-${var.project_name}-private-2a"
  }
}

resource "aws_subnet" "private_2c" {
  vpc_id            = aws_vpc.main.id
  cidr_block        = "10.0.12.0/24"
  availability_zone = "${var.aws_region}c"

  tags = {
    Name = "subnet-${var.project_name}-private-2c"
  }
}

# ----- 인터넷 게이트웨이 -----

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-igw"
  }
}

# ----- 라우트 테이블 -----

# 퍼블릭 라우트 테이블 (IGW 경유)
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name = "${var.project_name}-rtb-public"
  }
}

# 프라이빗 라우트 테이블 (NAT 삭제됨 — 인터넷 아웃바운드 없음)
resource "aws_route_table" "private_2a" {
  vpc_id = aws_vpc.main.id

  # NAT Gateway가 삭제되어 blackhole 상태 — 라우트 제거됨
  # NAT 필요 시 aws_nat_gateway + route 추가할 것

  tags = {
    Name = "${var.project_name}-rtb-private1-${var.aws_region}a"
  }
}

resource "aws_route_table" "private_2c" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "${var.project_name}-rtb-private2-${var.aws_region}c"
  }
}

# ----- 라우트 테이블 연결 -----

resource "aws_route_table_association" "public_2a" {
  subnet_id      = aws_subnet.public_2a.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "public_2c" {
  subnet_id      = aws_subnet.public_2c.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table_association" "private_2a" {
  subnet_id      = aws_subnet.private_2a.id
  route_table_id = aws_route_table.private_2a.id
}

resource "aws_route_table_association" "private_2c" {
  subnet_id      = aws_subnet.private_2c.id
  route_table_id = aws_route_table.private_2c.id
}

# ----- VPC Endpoint (S3 Gateway) -----

resource "aws_vpc_endpoint" "s3" {
  vpc_id       = aws_vpc.main.id
  service_name = "com.amazonaws.${var.aws_region}.s3"

  route_table_ids = [
    aws_route_table.private_2a.id,
    aws_route_table.private_2c.id,
  ]

  tags = {
    Name = "${var.project_name}-vpce-s3"
  }
}

# ----- RDS 서브넷 그룹 -----

resource "aws_db_subnet_group" "public" {
  name        = "${var.project_name}-rds-public-subnet-group"
  description = "${var.project_name}-rds-public-subnet-group"

  subnet_ids = [
    aws_subnet.public_2a.id,
    aws_subnet.public_2c.id,
  ]

  tags = {
    Name = "${var.project_name}-rds-public-subnet-group"
  }
}

resource "aws_db_subnet_group" "all" {
  name        = "${var.project_name}-rds-subnet-group"
  description = "${var.project_name}-rds-private-subnet-group"

  subnet_ids = [
    aws_subnet.public_2a.id,
    aws_subnet.public_2c.id,
    aws_subnet.private_2a.id,
    aws_subnet.private_2c.id,
  ]

  tags = {
    Name = "${var.project_name}-rds-subnet-group"
  }
}
