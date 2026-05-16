#!/bin/bash
# =============================================================
# Terraform Import Script
# 기존 AWS 리소스를 Terraform state로 가져오기
#
# 사용법:
#   1. terraform init 실행
#   2. bash import.sh
#   3. terraform plan 으로 변경사항 없음(No changes) 확인
# =============================================================

set -e

echo "=== Terraform Import 시작 ==="

# --- Security Groups ---
echo "[1/9] Security Groups import..."
terraform import aws_security_group.alb sg-0448b4b6e06a6b7d9
terraform import aws_security_group.ec2_public sg-02a21c4447489e4a1
terraform import aws_security_group.ec2 sg-0d1b3303b156d8223
terraform import aws_security_group.rds sg-06185c117531b0b33

# --- EC2 ---
echo "[2/9] EC2 import..."
# aws_instance.app (i-02816d0b1f81bf2b0) — terminated, 제거됨
# aws_instance.app_v2, spot instances는 Terraform이 직접 생성하므로 import 불필요

# --- RDS ---
echo "[3/9] RDS import..."
terraform import aws_db_instance.mysql beta-rds-public
terraform import aws_db_instance.mssql beta-mssql-web

# --- S3 ---
echo "[4/9] S3 import..."
terraform import aws_s3_bucket.media megalife-beta-media
terraform import aws_s3_bucket.deploy megalife-beta-deploy

# --- ALB ---
echo "[5/9] ALB import..."
terraform import aws_lb.app arn:aws:elasticloadbalancing:ap-northeast-2:235304388437:loadbalancer/app/beta-alb/4b168bc1d23bc7d7
terraform import aws_lb_target_group.app arn:aws:elasticloadbalancing:ap-northeast-2:235304388437:targetgroup/beta-tg-8080/f8a2eeb931bec806
terraform import aws_lb_listener.http arn:aws:elasticloadbalancing:ap-northeast-2:235304388437:listener/app/beta-alb/4b168bc1d23bc7d7/57de2e33b0dcf6de
# NOTE: aws_lb_target_group_attachment는 import 미지원 → terraform plan시 create됨 (기존 등록과 동일하므로 안전)

# --- IAM ---
echo "[6/9] IAM Roles import..."
terraform import aws_iam_role.ec2 beta-ec2-role
terraform import aws_iam_role.codedeploy beta-codedeploy-role

echo "[7/9] IAM Instance Profile import..."
terraform import aws_iam_instance_profile.ec2 beta-ec2-role

echo "[8/9] IAM Policy Attachments import..."
terraform import aws_iam_role_policy_attachment.ec2_ssm beta-ec2-role/arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore
terraform import aws_iam_role_policy_attachment.ec2_ecr beta-ec2-role/arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly
terraform import aws_iam_role_policy_attachment.ec2_s3 beta-ec2-role/arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess
terraform import aws_iam_role_policy_attachment.codedeploy beta-codedeploy-role/arn:aws:iam::aws:policy/service-role/AWSCodeDeployRole

# --- CodeDeploy ---
echo "[9/9] CodeDeploy import..."
terraform import aws_codedeploy_app.app megalife-beta
terraform import aws_codedeploy_deployment_group.app megalife-beta:megalife-beta-dg

echo ""
echo "=== Import 완료! ==="
echo "terraform plan 으로 확인하세요."
