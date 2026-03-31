#!/bin/bash

echo "[stop] Stopping application..."

PID=$(pgrep -f "app.jar")

if [ -n "$PID" ]; then
  echo "[stop] Killing PID: $PID"
  kill -15 "$PID"
  sleep 5

  if ps -p "$PID" > /dev/null 2>&1; then
    echo "[stop] Force killing PID: $PID"
    kill -9 "$PID"
  fi

  echo "[stop] Application stopped."
else
  echo "[stop] No running application found."
fi
