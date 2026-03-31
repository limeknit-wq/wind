#!/bin/bash

echo "[start] Starting application..."

cd /home/ec2-user/app

nohup java -jar -Dspring.profiles.active=beta app.jar > /home/ec2-user/app/app.log 2>&1 &

echo "[start] Application started with PID: $!"
