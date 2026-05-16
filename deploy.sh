#!/bin/bash
set -e

# ── 설정 ──────────────────────────────────────────────────────────────
EC2_IP="43.201.146.60"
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
ssh -i "${PEM_KEY}" -o StrictHostKeyChecking=no "${EC2_USER}@${EC2_IP}" bash << EOF
  set -e

  # 기존 프로세스 종료
  OLD_PID=\$(pgrep -f "${JAR_NAME}" || true)
  if [ -n "\$OLD_PID" ]; then
    echo "기존 프로세스 종료 (PID=\$OLD_PID)"
    sudo kill "\$OLD_PID"
    sleep 3
  fi

  # 로그 디렉토리
  mkdir -p ${REMOTE_DIR}/logs

  # 새 앱 시작
  nohup java -jar \
    -Dspring.profiles.active=${SPRING_PROFILE} \
    -Xms512m -Xmx1024m \
    ${REMOTE_DIR}/${JAR_NAME} \
    > ${REMOTE_DIR}/logs/app.log 2>&1 &

  echo "앱 시작됨 (PID=\$!)"
  echo "로그: ${REMOTE_DIR}/logs/app.log"
EOF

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
