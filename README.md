# infra

Docker Compose로 **DB + AI + backend + front** 한 번에 실행합니다.

주제·API·UI가 정해지기 전에도 올려 둘 수 있는 **스켈레톤**입니다. 서비스 코드는 각 레포에서 개발하고, 여기서는 컨테이너 조합만 관리합니다.

## 폴더 구조

```text
sejonghackathon/
  front/
  backend/
  AI/
  infra/          ← 이 레포 (docker-compose.yml)
```

## 클론

```bash
mkdir sejonghackathon && cd sejonghackathon
git clone https://github.com/sejonghackathon/front.git
git clone https://github.com/sejonghackathon/backend.git
git clone https://github.com/sejonghackathon/AI.git
git clone https://github.com/sejonghackathon/infra.git
```

## 실행

```bash
cd infra
cp .env.example .env   # 필요 시 수정
docker compose up --build
```

| 서비스 | URL |
|--------|-----|
| front | http://localhost:5173 |
| backend | http://localhost:8001/api/health |
| AI | http://localhost:8000/health |
| MySQL | localhost:3306 |

## DB

- **MySQL 8** (해커톤 기본 추천 — 팀원 익숙도 높고, backend `.env.example`과 동일)
- DB **컨테이너·volume**은 이 레포(`docker-compose.yml`)
- **모델·CRUD·API**는 `backend` 레포

기본 접속 정보 (`.env.example`과 동일):

- DB: `sejonghackathon`
- User: `app` / Password: `app`
- URL: `mysql+pymysql://app:app@localhost:3306/sejonghackathon`

## 로컬 개발 (Docker 없이)

각 레포 README대로 개별 실행 가능. DB만 Docker로 띄우기:

```bash
docker compose up db
```

## DB 문제 해결

MySQL이 재시작 루프에 빠지면:

```bash
./reset-db.sh
```

이것만 실행하면 됨. 볼륨 삭제 → 재생성 → 시드 자동 적용.

## ⚠️ 절대 하면 안 되는 것

- `docker-compose.yml` MySQL `command`에 세션 옵션 넣기
  (`character-set-client`, `character-set-connection`, `character-set-results`)
- `down -v` 없이 charset 옵션 변경 후 재시작
  (기존 볼륨과 충돌하여 크래시)

## Git

이 폴더만 독립 레포 — `infra/` 안에서 `git push`.
