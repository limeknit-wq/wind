#!/bin/bash
# 사용법:
#   ./allow-my-ip-alb.sh                       # 현재 공인 IP 만 추가
#   ./allow-my-ip-alb.sh 118.235.10.227        # 지정 IP 만 추가
#   ./allow-my-ip-alb.sh 118.235.10.227 1.2.3.4   # 여러 IP 한 번에
#   ALSO_KEEP_CURRENT=1 ./allow-my-ip-alb.sh 1.2.3.4  # 지정 IP + 현재 IP 함께
ALB_SG="sg-0448b4b6e06a6b7d9"
RDS_SG="sg-0800b5fdb76f607f7"
REGION="ap-northeast-2"

# IP 목록 결정 — 인자 우선, 없으면 현재 공인 IP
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

# 보안그룹에 IP 추가 함수 (기존 규칙 유지). InvalidPermission.Duplicate 는 정상 처리.
add_ip() {
  local sg_id=$1
  local sg_name=$2
  local port=$3
  local ip=$4

  existing=$(aws ec2 describe-security-groups --region "$REGION" --group-ids "$sg_id" \
    --query "SecurityGroups[0].IpPermissions[?FromPort==\`$port\`].IpRanges[?CidrIp==\`$ip/32\`].CidrIp" \
    --output text 2>/dev/null)
  if [ -n "$existing" ] && [ "$existing" != "None" ]; then
    echo "  이미 등록됨: $sg_name port=$port cidr=$ip/32"
    return
  fi
  err=$(aws ec2 authorize-security-group-ingress --region "$REGION" --group-id "$sg_id" \
    --protocol tcp --port "$port" --cidr "$ip/32" 2>&1 >/dev/null)
  if [ -z "$err" ]; then
    echo "  추가: $sg_name port=$port cidr=$ip/32"
  elif echo "$err" | grep -q "InvalidPermission.Duplicate"; then
    echo "  이미 등록됨(duplicate): $sg_name port=$port cidr=$ip/32"
  else
    echo "  실패: $sg_name port=$port cidr=$ip/32 — $err"
  fi
}

for ip in "${IPS[@]}"; do
  echo ""
  echo "── $ip ──"
  echo "[ALB] beta-sg-alb (80, 443)"
  add_ip "$ALB_SG" "ALB" 80   "$ip"
  add_ip "$ALB_SG" "ALB" 443  "$ip"
  echo "[RDS] beta-sg-mssql-rds (1433)"
  add_ip "$RDS_SG" "RDS" 1433 "$ip"
done

echo ""
echo "완료: ${IPS[*]} (ALB 80/443, RDS 1433)"
