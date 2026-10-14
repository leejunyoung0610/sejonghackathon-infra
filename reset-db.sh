#!/bin/bash
# DB 완전 초기화 (볼륨 삭제 → 재생성 → 시드 자동 적용)
set -e
cd "$(dirname "$0")"
# 컨테이너와 이 compose 프로젝트의 볼륨(mysql_data 등)을 삭제한다. 폴더 이름과 무관하게 동작.
docker compose down -v
echo "Waiting for MySQL (시드 적재 완료까지)..."
docker compose up -d --wait db
# 비밀번호는 명령행 인자 대신 컨테이너 안의 환경변수(MYSQL_PWD)로 전달
docker compose exec -T db sh -c \
  'MYSQL_PWD="$MYSQL_PASSWORD" mysql -u"$MYSQL_USER" "$MYSQL_DATABASE" -e "SELECT COUNT(*) AS curriculum_rows FROM curriculum_courses;"' \
  && echo "✅ DB ready" || echo "❌ DB not ready, wait more"
