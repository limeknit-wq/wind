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
PEM_KEY="${PROJECT_ROOT}/beta-ec2-keypair.pem"
JAR_PATH="${PROJECT_ROOT}/app/build/libs/${JAR_NAME}"

echo "=== [1/3] Gradle 빌드 ==="
cd "${PROJECT_ROOT}"
./gradlew :app:bootJar -x test --quiet
echo "빌드 완료: ${JAR_PATH}"

echo ""
echo "=== [2/3] EC2로 JAR 전송 ==="
scp -i "${PEM_KEY}" -o StrictHostKeyChecking=no \
    "${JAR_PATH}" "${EC2_USER}@${EC2_IP}:${REMOTE_DIR}/${JAR_NAME}"
echo "전송 완료"

echo ""
echo "=== [3/3] EC2에서 앱 재시작 ==="
ssh -i "${PEM_KEY}" -o StrictHostKeyChecking=no "${EC2_USER}@${EC2_IP}" bash << EOF
  set -e

  # 기존 프로세스 종료
  OLD_PID=\$(pgrep -f "${JAR_NAME}" || true)
  if [ -n "\$OLD_PID" ]; then
    echo "기존 프로세스 종료 (PID=\$OLD_PID)"
    kill "\$OLD_PID"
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
echo "=== 배포 완료 ==="
echo "헬스체크: curl http://${EC2_IP}:8080/actuator/health"
echo "로그 확인: ssh -i ${PEM_KEY} ${EC2_USER}@${EC2_IP} 'tail -f ${REMOTE_DIR}/logs/app.log'"
