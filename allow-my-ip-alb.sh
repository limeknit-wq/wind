#!/bin/bash
ALB_SG="sg-0448b4b6e06a6b7d9"
RDS_SG="sg-0800b5fdb76f607f7"
REGION="ap-northeast-2"

# 현재 공인 IP 가져오기
MY_IP=$(curl -s https://checkip.amazonaws.com)
if [ -z "$MY_IP" ]; then
  echo "IP 조회 실패"
  exit 1
fi
echo "현재 IP: $MY_IP"

# 보안그룹에 현재 IP 추가 함수 (기존 규칙 유지)
add_ip() {
  local sg_id=$1
  local sg_name=$2
  local port=$3

  existing=$(aws ec2 describe-security-groups --region $REGION --group-ids "$sg_id" \
    --query "SecurityGroups[0].IpPermissions[?FromPort==\`$port\`].IpRanges[?CidrIp==\`$MY_IP/32\`].CidrIp" \
    --output text 2>/dev/null)
  if [ -n "$existing" ] && [ "$existing" != "None" ]; then
    echo "  이미 등록됨: $sg_name port=$port cidr=$MY_IP/32"
  else
    aws ec2 authorize-security-group-ingress --region $REGION --group-id "$sg_id" \
      --protocol tcp --port "$port" --cidr "$MY_IP/32" > /dev/null 2>&1
    echo "  추가: $sg_name port=$port cidr=$MY_IP/32"
  fi
}

echo ""
echo "[ALB] beta-sg-alb (80, 443)"
add_ip "$ALB_SG" "ALB" 80
add_ip "$ALB_SG" "ALB" 443

echo ""
echo "[RDS] beta-sg-mssql-rds (1433)"
add_ip "$RDS_SG" "RDS" 1433

echo ""
echo "완료: $MY_IP 허용됨 (ALB 80/443, RDS 1433)"
