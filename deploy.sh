#!/bin/bash
set -e

# ── 설정 ──────────────────────────────────────────────────────────────
EC2_IP="13.209.130.105"
EC2_USER="ec2-user"
APP_NAME="app"
JAR_NAME="app-0.0.1.jar"
REMOTE_DIR="/home/ec2-user"
SPRING_PROFILE="beta"
# ──────────────────────────────────────────────────────────────────────

PROJECT_ROOT="$(cd "$(dirname "$0")" && pwd)"
FRONT_ROOT="/Users/kimkinam/Desktop/megalife/megalife_front"
PEM_KEY="${PROJECT_ROOT}/beta-ec2-keypair.pem"
JAR_PATH="${PROJECT_ROOT}/app/build/libs/${JAR_NAME}"

echo "=== [0/4] Front git push ==="
cd "${FRONT_ROOT}"
git add -A
git commit -m "Auto commit" || true
git push origin main || true
echo "프론트 push 완료"

echo ""
echo "=== [1/4] Gradle 빌드 ==="
cd "${PROJECT_ROOT}"
./gradlew :app:bootJar -x test --quiet
echo "빌드 완료: ${JAR_PATH}"

echo ""
echo "=== [2/4] EC2로 JAR 전송 ==="
scp -i "${PEM_KEY}" -o StrictHostKeyChecking=no \
    "${JAR_PATH}" "${EC2_USER}@${EC2_IP}:${REMOTE_DIR}/${JAR_NAME}"
echo "전송 완료"

echo ""
echo "=== [3/4] EC2에서 앱 재시작 ==="
ssh -i "${PEM_KEY}" -o StrictHostKeyChecking=no "${EC2_USER}@${EC2_IP}" bash << 'ENDSSH'
  set -e

  # 기존 프로세스 종료
  OLD_PID=$(pgrep -f "app-0.0.1.jar" || true)
  if [ -n "$OLD_PID" ]; then
    echo "기존 프로세스 종료 (PID=$OLD_PID)"
    sudo kill "$OLD_PID"
    sleep 3
  fi

  # SSM Parameter Store에서 시크릿 로드
  echo "SSM에서 시크릿 로드..."
  REGION=ap-northeast-2
  PREFIX=/megalife/beta
  TMP=$(mktemp)
  aws ssm get-parameters-by-path \
    --region "$REGION" --path "$PREFIX" --recursive --with-decryption \
    --query 'Parameters[].[Name,Value]' --output text > "$TMP"

  while IFS=$'\t' read -r name value; do
    case "$name" in
      "$PREFIX/datasource/url")       export SPRING_DATASOURCE_URL="$value" ;;
      "$PREFIX/datasource/username")  export SPRING_DATASOURCE_USERNAME="$value" ;;
      "$PREFIX/datasource/password")  export SPRING_DATASOURCE_PASSWORD="$value" ;;
      "$PREFIX/aws/s3/access-key")    export AWS_S3_ACCESS_KEY="$value" ;;
      "$PREFIX/aws/s3/secret-key")    export AWS_S3_SECRET_KEY="$value" ;;
      "$PREFIX/ncp/sens/access-key")  export NCP_ACCESS_KEY="$value" ;;
      "$PREFIX/ncp/sens/secret-key")  export NCP_SECRET_KEY="$value" ;;
      "$PREFIX/ncp/sens/service-id")  export NCP_SENS_SERVICE_ID="$value" ;;
      "$PREFIX/ncp/sens/sender-phone") export NCP_SENS_SENDER="$value" ;;
      "$PREFIX/ncp/bizmsg/service-id") export NCP_BIZMSG_SERVICE_ID="$value" ;;
      "$PREFIX/codef/client-id")      export FC_CODEF_CLIENT_ID="$value" ;;
      "$PREFIX/codef/client-secret")  export FC_CODEF_CLIENT_SECRET="$value" ;;
      "$PREFIX/codef/public-key")     export FC_CODEF_PUBLIC_KEY="$value" ;;
      "$PREFIX/gemini/api-key")       export FC_GEMINI_API_KEY="$value" ;;
      "$PREFIX/maps/juso/confm-key")  export FC_JUSO_CONFM_KEY="$value" ;;
      "$PREFIX/maps/juso/coord-confm-key") export FC_JUSO_COORD_CONFM_KEY="$value" ;;
      "$PREFIX/maps/kakao/rest-api-key")   export FC_KAKAO_REST_API_KEY="$value" ;;
      "$PREFIX/maps/tmap/app-key")    export FC_TMAP_APP_KEY="$value" ;;
      "$PREFIX/toss/client-key")      export TOSS_CLIENT_KEY="$value" ;;
      "$PREFIX/toss/secret-key")      export TOSS_SECRET_KEY="$value" ;;
      "$PREFIX/toss/webhook-secret-key") export TOSS_WEBHOOK_SECRET_KEY="$value" ;;
    esac
  done < "$TMP"
  rm -f "$TMP"
  echo "시크릿 로드 완료 (URL=${SPRING_DATASOURCE_URL:0:30}...)"

  # 로그 디렉토리
  mkdir -p /home/ec2-user/logs

  # 새 앱 시작
  nohup java -jar \
    -Dspring.profiles.active=beta \
    -Xms512m -Xmx1024m \
    /home/ec2-user/app-0.0.1.jar \
    > /home/ec2-user/logs/app.log 2>&1 &

  echo "앱 시작됨 (PID=$!)"
  echo "로그: /home/ec2-user/logs/app.log"
ENDSSH

echo ""
echo ""
echo "=== [4/4] Back git push ==="
cd "${PROJECT_ROOT}"
git add -A
git commit -m "Auto commit" || true
git push origin main || true
echo "백엔드 push 완료"

echo ""
echo "=== 배포 완료 — 로그 스트리밍 시작 (Ctrl+C로 종료) ==="
ssh -i "${PEM_KEY}" -o StrictHostKeyChecking=no "${EC2_USER}@${EC2_IP}" \
    "tail -f ${REMOTE_DIR}/logs/app.log"
