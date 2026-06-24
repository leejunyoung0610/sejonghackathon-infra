#!/bin/bash
# DB 완전 초기화 (볼륨 포함)
cd "$(dirname "$0")"
docker compose down
docker volume rm infra_mysql_data 2>/dev/null || true
docker compose up -d db
echo "Waiting for MySQL..."
sleep 10
docker exec infra-db-1 mysql -uroot -proot \
  -e "SELECT COUNT(*) AS total FROM sejonghackathon.curriculum_courses;" \
  2>/dev/null && echo "✅ DB ready" || echo "❌ DB not ready, wait more"
