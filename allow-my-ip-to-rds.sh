#!/bin/bash
RDS_SG="sg-0800b5fdb76f607f7"
REGION="ap-northeast-2"

# 현재 공인 IP ��져오기
MY_IP=$(curl -s https://checkip.amazonaws.com)
if [ -z "$MY_IP" ]; then
  echo "IP 조회 실패"
  exit 1
fi
echo "���재 IP: $MY_IP"

# MSSQL RDS 보안그룹에 IP 추가
echo ""
echo "[RDS] beta-sg-mssql-rds (1433)"
existing=$(aws ec2 describe-security-groups --region $REGION --group-ids "$RDS_SG" \
  --query "SecurityGroups[0].IpPermissions[?FromPort==\`1433\`].IpRanges[?CidrIp==\`$MY_IP/32\`].CidrIp" \
  --output text 2>/dev/null)
if [ -n "$existing" ] && [ "$existing" != "None" ]; then
  echo "  이미 등록됨: RDS port=1433 cidr=$MY_IP/32"
else
  aws ec2 authorize-security-group-ingress --region $REGION --group-id "$RDS_SG" \
    --protocol tcp --port 1433 --cidr "$MY_IP/32" > /dev/null 2>&1
  echo "  추가: RDS port=1433 cidr=$MY_IP/32"
fi

echo ""
echo "완료: $MY_IP → MSSQL RDS 1433 허용됨"
