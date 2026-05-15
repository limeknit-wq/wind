variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-northeast-2"
}

variable "project_name" {
  description = "프로젝트 이름 prefix"
  type        = string
  default     = "beta"
}

# VPC / Subnet
variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "public_subnet_ids" {
  description = "퍼블릭 서브넷 ID 목록 (ALB용)"
  type        = list(string)
}

variable "ec2_subnet_id" {
  description = "EC2가 위치한 서브넷 ID"
  type        = string
}

# EC2
variable "ec2_ami" {
  description = "EC2 AMI ID"
  type        = string
}

variable "ec2_instance_type" {
  description = "EC2 인스턴스 타입"
  type        = string
  default     = "t3.small"
}

variable "ec2_key_name" {
  description = "EC2 SSH 키페어 이름"
  type        = string
}

# RDS
variable "rds_identifier" {
  description = "RDS 인스턴스 식별자"
  type        = string
  default     = "beta-rds-public"
}

variable "rds_instance_class" {
  description = "RDS 인스턴스 클래스"
  type        = string
  default     = "db.t3.micro"
}

variable "rds_username" {
  description = "RDS 마스터 사용자 이름"
  type        = string
  sensitive   = true
}

variable "rds_password" {
  description = "RDS 마스터 비밀번호"
  type        = string
  sensitive   = true
}

variable "rds_allocated_storage" {
  description = "RDS 할당 스토리지 (GB)"
  type        = number
  default     = 20
}

# MSSQL RDS
variable "mssql_rds_identifier" {
  description = "MSSQL RDS 인스턴스 식별자"
  type        = string
  default     = "beta-mssql-rds-public"
}

variable "mssql_rds_instance_class" {
  description = "MSSQL RDS 인스턴스 클래스"
  type        = string
  default     = "db.r5.xlarge"
}

variable "mssql_rds_username" {
  description = "MSSQL RDS 마스터 사용자 이름"
  type        = string
  sensitive   = true
}

variable "mssql_rds_password" {
  description = "MSSQL RDS 마스터 비밀번호"
  type        = string
  sensitive   = true
}

variable "mssql_rds_allocated_storage" {
  description = "MSSQL RDS 할당 스토리지 (GB)"
  type        = number
  default     = 2000
}

# Vector DB (Python FastAPI)
variable "vector_db_instance_type" {
  description = "Vector DB EC2 인스턴스 타입"
  type        = string
  default     = "t3.small"
}

# OpenSearch
variable "opensearch_instance_type" {
  description = "OpenSearch 인스턴스 타입"
  type        = string
  default     = "t3.small.search"
}

variable "opensearch_volume_size" {
  description = "OpenSearch EBS 볼륨 크기 (GB)"
  type        = number
  default     = 20
}

variable "opensearch_master_user" {
  description = "OpenSearch 마스터 사용자 이름"
  type        = string
  sensitive   = true
}

variable "opensearch_master_password" {
  description = "OpenSearch 마스터 비밀번호 (대소문자+숫자+특수문자 포함 8자 이상)"
  type        = string
  sensitive   = true
}

# Domain
variable "domain_name" {
  description = "도메인 이름"
  type        = string
  default     = "sbt-root.com"
}
