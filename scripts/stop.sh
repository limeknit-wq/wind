#!/bin/bash

echo "[stop] Stopping application..."

PIDS=$(pgrep -f "app.*\.jar" || true)

if [ -n "$PIDS" ]; then
  echo "[stop] Killing PIDs: $PIDS"
  echo "$PIDS" | xargs kill -15 2>/dev/null || true
  sleep 5

  REMAINING=$(pgrep -f "app.*\.jar" || true)
  if [ -n "$REMAINING" ]; then
    echo "[stop] Force killing PIDs: $REMAINING"
    echo "$REMAINING" | xargs kill -9 2>/dev/null || true
  fi

  echo "[stop] Application stopped."
else
  echo "[stop] No running application found."
fi
