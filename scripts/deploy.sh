#!/bin/bash
set -e

# ── 설정 ──────────────────────────────────────────────────────────────
EC2_IP="3.36.250.153"
EC2_USER="ec2-user"
APP_NAME="app"
JAR_NAME="app-0.0.1.jar"
REMOTE_DIR="/home/ec2-user"
SPRING_PROFILE="beta"
# ──────────────────────────────────────────────────────────────────────

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
# 프론트 디렉토리 자동 탐지 — PROJECT_ROOT 형제(megalife-back/../megalife-front) 우선,
# 없으면 알려진 절대 경로 후보들 시도
if [ -d "${PROJECT_ROOT}/../megalife-front" ]; then
  FRONT_ROOT="$(cd "${PROJECT_ROOT}/../megalife-front" && pwd)"
elif [ -d "/Users/kimkinam/Desktop/megalife/megalife-front" ]; then
  FRONT_ROOT="/Users/kimkinam/Desktop/megalife/megalife-front"
elif [ -d "/Users/kimkinam/Desktop/megalife/megalife_front" ]; then
  FRONT_ROOT="/Users/kimkinam/Desktop/megalife/megalife_front"
else
  echo "ERROR: 프론트 디렉토리를 찾을 수 없습니다"
  exit 1
fi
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
  # set -e 사용하지 않음 — kill/pgrep/read 등이 non-zero 반환 시 스크립트 중단 방지

  # 기존 프로세스 종료 — app.jar, app-0.0.1.jar 모두 대상
  OLD_PIDS=$(pgrep -f "app.*\.jar" || true)
  if [ -n "$OLD_PIDS" ]; then
    echo "기존 프로세스 종료 (PIDs: $(echo $OLD_PIDS | tr '\n' ' '))"
    echo "$OLD_PIDS" | xargs sudo kill 2>/dev/null || true
    sleep 3
    # 아직 살아있으면 강제 종료
    REMAINING=$(pgrep -f "app.*\.jar" || true)
    if [ -n "$REMAINING" ]; then
      echo "강제 종료 (PIDs: $(echo $REMAINING | tr '\n' ' '))"
      echo "$REMAINING" | xargs sudo kill -9 2>/dev/null || true
      sleep 1
    fi
  fi

  # SSM Parameter Store에서 시크릿 로드
  echo "SSM에서 시크릿 로드..."
  REGION=ap-northeast-2
  PREFIX=/megalife/beta
  TMP=$(mktemp)
  if ! aws ssm get-parameters-by-path \
    --region "$REGION" --path "$PREFIX" --recursive --with-decryption \
    --query 'Parameters[].[Name,Value]' --output text > "$TMP"; then
    echo "ERROR: SSM 파라미터 로드 실패!"
    rm -f "$TMP"
    exit 1
  fi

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
      "$PREFIX/ncp/bizmsg/plus-friend-id") export NCP_BIZMSG_PLUS_FRIEND_ID="$value" ;;
      "$PREFIX/ncp/bizmsg/template-code-survey") export NCP_BIZMSG_TEMPLATE_CODE_SURVEY="$value" ;;
      "$PREFIX/fc/survey/public-base-url") export FC_SURVEY_PUBLIC_BASE_URL="$value" ;;
      "$PREFIX/codef/client-id")      export FC_CODEF_CLIENT_ID="$value" ;;
      "$PREFIX/codef/client-secret")  export FC_CODEF_CLIENT_SECRET="$value" ;;
      "$PREFIX/codef/public-key")     export FC_CODEF_PUBLIC_KEY="$value" ;;
      "$PREFIX/gemini/api-key")       export FC_GEMINI_API_KEY="$value" ;;
      "$PREFIX/openweather/api-key")  export FC_OPENWEATHER_API_KEY="$value" ;;
      "$PREFIX/maps/juso/confm-key")  export FC_JUSO_CONFM_KEY="$value" ;;
      "$PREFIX/maps/juso/coord-confm-key") export FC_JUSO_COORD_CONFM_KEY="$value" ;;
      "$PREFIX/maps/kakao/rest-api-key")   export FC_KAKAO_REST_API_KEY="$value" ;;
      "$PREFIX/maps/tmap/app-key")    export FC_TMAP_APP_KEY="$value" ;;
      "$PREFIX/toss/client-key")      export TOSS_CLIENT_KEY="$value" ;;
      "$PREFIX/toss/secret-key")      export TOSS_SECRET_KEY="$value" ;;
      "$PREFIX/toss/webhook-secret-key") export TOSS_WEBHOOK_SECRET_KEY="$value" ;;
      "$PREFIX/crypto/aes-key")       export FC_CRYPTO_AES_KEY="$value" ;;
      "$PREFIX/popbill/link-id")      export FC_POPBILL_LINK_ID="$value" ;;
      "$PREFIX/popbill/secret-key")   export FC_POPBILL_SECRET_KEY="$value" ;;
      "$PREFIX/popbill/corp-num")     export FC_POPBILL_CORP_NUM="$value" ;;
      "$PREFIX/popbill/user-id")      export FC_POPBILL_USER_ID="$value" ;;
      "$PREFIX/popbill/webhook-key")  export FC_POPBILL_WEBHOOK_KEY="$value" ;;
      "$PREFIX/popbill/sender-num")   export FC_POPBILL_SENDER_NUM="$value" ;;
      "$PREFIX/popbill/sender-name")  export FC_POPBILL_SENDER_NAME="$value" ;;
      "$PREFIX/popbill/test")         export FC_POPBILL_TEST="$value" ;;
    esac
  done < "$TMP" || true
  rm -f "$TMP"
  echo "시크릿 로드 완료 (URL=${SPRING_DATASOURCE_URL:0:30}...)"

  # 로그 디렉토리
  mkdir -p /home/ec2-user/logs

  # 새 앱 시작 — JVM timezone을 KST 고정 (EC2 OS는 UTC이지만 DB·도메인 로직은 한국 시간 기준)
  nohup java -jar \
    -Duser.timezone=Asia/Seoul \
    -Dspring.profiles.active=beta \
    -Xms1g -Xmx5g \
    /home/ec2-user/app-0.0.1.jar \
    >> /home/ec2-user/logs/app.log 2>&1 &
  NEW_PID=$!

  # 프로세스 기동 확인
  sleep 2
  if kill -0 "$NEW_PID" 2>/dev/null; then
    echo "앱 시작됨 (PID=$NEW_PID)"
    echo "로그: /home/ec2-user/logs/app.log"
  else
    echo "ERROR: 앱 시작 실패! 로그 확인:"
    tail -20 /home/ec2-user/logs/app.log
    exit 1
  fi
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
