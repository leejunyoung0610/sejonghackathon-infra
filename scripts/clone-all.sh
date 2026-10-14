#!/usr/bin/env bash
# sejonghackathon-infra 옆(같은 상위 폴더)에 backend·front 저장소를 클론한다.
#   <작업폴더>/sejonghackathon-infra    ← 이 저장소
#   <작업폴더>/sejonghackathon-backend
#   <작업폴더>/sejonghackathon-front
# 사용: ./scripts/clone-all.sh   (이미 있는 폴더는 건너뜀)
set -euo pipefail

OWNER="${GITHUB_OWNER:-leejunyoung0610}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

for repo in sejonghackathon-backend sejonghackathon-front; do
  if [ -d "$ROOT/$repo/.git" ]; then
    echo "skip: $ROOT/$repo (이미 있음)"
  else
    git clone "https://github.com/$OWNER/$repo.git" "$ROOT/$repo"
  fi
done

echo
echo "완료. 실행: cd \"$ROOT/sejonghackathon-infra\" && docker compose up --build"
