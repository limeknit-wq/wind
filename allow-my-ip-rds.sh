#!/bin/bash
# 사용법:
#   ./allow-my-ip-rds.sh                       # 현재 공인 IP 만 추가
#   ./allow-my-ip-rds.sh 118.235.10.227        # 지정 IP 만 추가
#   ./allow-my-ip-rds.sh 118.235.10.227 1.2.3.4   # 여러 IP 한 번에
#   ALSO_KEEP_CURRENT=1 ./allow-my-ip-rds.sh 1.2.3.4  # 지정 IP + 현재 IP 함께
RDS_SG="sg-0800b5fdb76f607f7"
REGION="ap-northeast-2"

IPS=("$@")
if [ "${#IPS[@]}" -eq 0 ] || [ "${ALSO_KEEP_CURRENT:-0}" = "1" ]; then
  CUR_IP=$(curl -s https://checkip.amazonaws.com)
  if [ -z "$CUR_IP" ]; then
    if [ "${#IPS[@]}" -eq 0 ]; then echo "현재 공인 IP 조회 실패"; exit 1; fi
  else
    IPS+=("$CUR_IP")
  fi
fi
echo "허용할 IP: ${IPS[*]}"

add_ip() {
  local ip=$1
  existing=$(aws ec2 describe-security-groups --region "$REGION" --group-ids "$RDS_SG" \
    --query "SecurityGroups[0].IpPermissions[?FromPort==\`1433\`].IpRanges[?CidrIp==\`$ip/32\`].CidrIp" \
    --output text 2>/dev/null)
  if [ -n "$existing" ] && [ "$existing" != "None" ]; then
    echo "  이미 등록됨: RDS port=1433 cidr=$ip/32"
    return
  fi
  err=$(aws ec2 authorize-security-group-ingress --region "$REGION" --group-id "$RDS_SG" \
    --protocol tcp --port 1433 --cidr "$ip/32" 2>&1 >/dev/null)
  if [ -z "$err" ]; then
    echo "  추가: RDS port=1433 cidr=$ip/32"
  elif echo "$err" | grep -q "InvalidPermission.Duplicate"; then
    echo "  이미 등록됨(duplicate): RDS port=1433 cidr=$ip/32"
  else
    echo "  실패: RDS port=1433 cidr=$ip/32 — $err"
  fi
}

echo ""
echo "[RDS] beta-sg-mssql-rds (1433)"
for ip in "${IPS[@]}"; do add_ip "$ip"; done

echo ""
echo "완료: ${IPS[*]} → MSSQL RDS 1433 허용됨"
