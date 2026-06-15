#!/bin/bash

echo "[stop] Stopping application..."

# 옛 jar 명(`app-0.0.1.jar`)과 새 jar 명(`app.jar`) 둘 다 잡도록 보수적 패턴.
# pgrep -f 의 "app.jar" 정규식은 `app` + 임의1char + `jar` 매칭이라 `app-0.0.1.jar` 누락.
# `\.jar` 또는 `app.*\.jar` 를 쓰면 양쪽 다 매칭.
PIDS=$(pgrep -f "app.*\.jar")

if [ -n "$PIDS" ]; then
  echo "[stop] Killing PIDs: $PIDS"
  echo "$PIDS" | xargs kill -15 2>/dev/null
  sleep 5

  REMAINING=$(pgrep -f "app.*\.jar")
  if [ -n "$REMAINING" ]; then
    echo "[stop] Force killing PIDs: $REMAINING"
    echo "$REMAINING" | xargs kill -9 2>/dev/null
  fi

  echo "[stop] Application stopped."
else
  echo "[stop] No running application found."
fi
