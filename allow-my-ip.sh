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

# 보안그룹의 기존 IP 규칙 교체 함수
update_sg() {
  local sg_id=$1
  local sg_name=$2
  shift 2
  local ports=("$@")

  # 기존 IP 규칙 제거
  aws ec2 describe-security-groups --region $REGION --group-ids "$sg_id" \
    --query 'SecurityGroups[0].IpPermissions[*].[FromPort,IpRanges[0].CidrIp]' \
    --output text 2>/dev/null | while read -r port cidr; do
      if [ -n "$cidr" ] && [ "$cidr" != "None" ]; then
        aws ec2 revoke-security-group-ingress --region $REGION --group-id "$sg_id" \
          --protocol tcp --port "$port" --cidr "$cidr" > /dev/null 2>&1
        echo "  제거: $sg_name port=$port cidr=$cidr"
      fi
  done

  # 현재 IP 추가
  for port in "${ports[@]}"; do
    aws ec2 authorize-security-group-ingress --region $REGION --group-id "$sg_id" \
      --protocol tcp --port "$port" --cidr "$MY_IP/32" > /dev/null 2>&1
  done
  echo "  추가: $sg_name ports=${ports[*]} cidr=$MY_IP/32"
}

echo ""
echo "[ALB] beta-sg-alb"
update_sg "$ALB_SG" "ALB" 80 443

echo ""
echo "[RDS] beta-sg-mssql-rds"
update_sg "$RDS_SG" "RDS" 1433

echo ""
echo "완료: $MY_IP 허용됨 (ALB 80/443, RDS 1433)"
