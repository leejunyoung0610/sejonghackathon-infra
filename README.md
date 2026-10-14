# sejonghackathon-infra

세종대 공학인증(ABEEK) 졸업요건 판정 시스템을 **Docker Compose 한 번으로** 띄우는 저장소입니다.
MySQL 8(시드 자동 적재) + backend(Spring Boot) + front(React/Vite)를 함께 실행합니다.

프로젝트 소개·아키텍처·API 예시는 [sejonghackathon](https://github.com/leejunyoung0610/sejonghackathon) 저장소에 있습니다.

## 폴더 구조

세 저장소를 **같은 상위 폴더 아래 형제 디렉터리**로 둡니다. `docker-compose.yml`이 `../sejonghackathon-backend`, `../sejonghackathon-front`를 참조합니다.

```text
<작업폴더>/
  sejonghackathon-infra/     ← 이 저장소 (docker-compose.yml)
  sejonghackathon-backend/   ← Spring Boot + seed/ SQL·alias
  sejonghackathon-front/     ← React + Vite
```

다른 이름·위치로 클론했다면 `.env`에서 `BACKEND_DIR`, `FRONT_DIR`로 경로를 지정하면 됩니다.

## 클론

```bash
git clone https://github.com/leejunyoung0610/sejonghackathon-infra.git
git clone https://github.com/leejunyoung0610/sejonghackathon-backend.git
git clone https://github.com/leejunyoung0610/sejonghackathon-front.git
```

또는 infra만 클론한 뒤 스크립트로 나머지를 형제 폴더에 받습니다 (이미 있는 폴더는 건너뜀).

```bash
git clone https://github.com/leejunyoung0610/sejonghackathon-infra.git
cd sejonghackathon-infra && ./scripts/clone-all.sh
```

## 실행

```bash
cd sejonghackathon-infra
cp .env.example .env   # 선택 (기본값으로도 동작)
docker compose up --build
```

첫 실행 때 MySQL이 `seed/` SQL 35개 파일(스키마·공통 교양·11개 학과)을 적재합니다. DB healthcheck는 적재가 끝난 뒤에 통과하고, backend는 그 다음에 기동합니다.

| 서비스 | URL |
|--------|-----|
| front | http://localhost:5173 |
| backend | http://localhost:8001/api/health |
| MySQL | localhost:3306 (DB `sejonghackathon`, user `app` / `app`) |

AI 서버는 비공개 팀 저장소라 기본 실행에서 제외했습니다(ABEEK 판정에는 필요 없음). 해당 저장소가 있다면 `docker compose --profile ai up --build`로 함께 띄울 수 있습니다.

## DB

- MySQL 8.0, `utf8mb4` (시드 파일마다 `SET NAMES utf8mb4`)
- 컨테이너·볼륨은 이 저장소, 스키마·시드·엔티티는 `sejonghackathon-backend`
- 기본 접속 정보 (`.env.example`과 동일)
  - JDBC URL: `jdbc:mysql://localhost:3306/sejonghackathon`
  - User `app` / Password `app`
- 호스트에서 이미 3306을 쓰고 있다면 `.env`의 `MYSQL_PORT`를 바꾸고, 로컬 backend 실행 시 `SPRING_DATASOURCE_URL`도 같은 포트로 넘깁니다.

## 로컬 개발 (DB만 Docker)

```bash
cd sejonghackathon-infra && docker compose up -d db
cd ../sejonghackathon-backend && ./gradlew bootRun              # :8001
cd ../sejonghackathon-front && npm install && npm run dev       # :5173
```

## DB 초기화

MySQL이 재시작 루프에 빠지거나 시드를 다시 적재하고 싶을 때:

```bash
./reset-db.sh
```

볼륨 삭제 → 재생성 → 시드 자동 적용 → `curriculum_courses` 행 수(3,929) 출력.

## 주의

- `docker-compose.yml`의 MySQL `command`에 세션 옵션(`character-set-client`, `character-set-connection`, `character-set-results`)을 넣으면 서버가 시작하지 않습니다. 서버 옵션(`character-set-server`, `collation-server`)만 둡니다.
- charset 옵션을 바꿨다면 기존 볼륨과 충돌하므로 `./reset-db.sh`(또는 `docker compose down -v`)로 볼륨부터 지웁니다.
- 시드 SQL을 추가할 때는 파일 맨 앞에 `SET NAMES utf8mb4;`를 둡니다. MySQL 이미지의 initdb 클라이언트는 기본 문자셋이 latin1이라, 없으면 한글이 깨진 채 적재됩니다.
