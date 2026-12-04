# JEJU MOMENT — 제주에서 보내는 특별한 순간

제주의 전시 · 공연 · 축제 · 팝업 · 문화공간과 오일장 · 오름 같은 "제주다운 곳"을 지도에서 한눈에 찾아보는 **제주 문화생활 서비스**입니다.
웹과 앱이 **같은 서버, 같은 DB** 를 씁니다. (수업 샘플 [lsy3709/jeju-hanbakwi](https://github.com/lsy3709/jeju-hanbakwi) 를 내 주제로 바꾼 `my-jeju` 브랜치)

```
[web  Next.js] ─┐                     ┌─ Supabase (PostgreSQL · 구글 로그인)
                ├─→ [api  FastAPI] ───┼─ Gemini (AI 꿀팁 · 도움말 챗봇)
[app  Flutter] ─┘                     └─ Open-Meteo (날씨)
```

## 목차

1. [제출물 — PPT · 영상 · 배포 주소](#1-제출물--ppt--영상--배포-주소)
2. [주요 기능](#2-주요-기능)
3. [폴더 구성](#3-폴더-구성)
4. [다시 열었을 때 실행하는 순서 (튜토리얼)](#4-다시-열었을-때-실행하는-순서-튜토리얼)
5. [검사 명령](#5-검사-명령)
6. [지키는 규칙](#6-지키는-규칙)
7. [문서](#7-문서)

## 1. 제출물 — PPT · 영상 · 배포 주소

파일은 `portfolio/` 폴더에 둡니다.

| 번호 | 무엇 | 어디 |
|---|---|---|
| 1 | 포트폴리오 PPT (16장) | [portfolio/jeju_moment_portfolio.pptx](portfolio/jeju_moment_portfolio.pptx) · [GitHub 에서 보기](https://github.com/knahyun9812/jeju-hanbakwi/blob/my-jeju/portfolio/jeju_moment_portfolio.pptx) |
| 2 | 기능 소개 영상 (2분 47초, 음성 해설 · 자막) | [portfolio/jeju_moment_intro.mp4](portfolio/jeju_moment_intro.mp4) |
| 3 | Vercel 배포 주소 | 웹 <https://jeju-hanbakwi-ten.vercel.app/> · 서버 <https://jeju-hanbakwi-api-three.vercel.app/docs> |
| 4 | 웹 배포 주소 QR 코드 | [portfolio/qr_web.png](portfolio/qr_web.png) |

<img src="portfolio/qr_web.png" alt="웹 배포 주소로 가는 QR 코드" width="180">

## 2. 주요 기능

| 탭 | 하는 일 |
|---|---|
| 홈 | 오늘 날씨 · 비 소식, 지도에 이번 달 행사 핀 |
| 문화생활 | 전시 · 공연 · 축제 · 팝업 · 스포츠 · 문화공간 목록과 지도, 상세(포스터 · 공식 정보 · AI 꿀팁) |
| 특별한 제주 | 오일장(오늘 열리는 장) · 오름 · 해수욕장 · 올레길 · 향토음식 · 신화와 박물관 |
| 나만의 리스트 | 가고 싶은 곳(하트) · 다녀온 곳 · 내 캘린더(갈 날 정하기) |
| 도움말 챗봇 | 탭 설명 · 자주 묻는 질문, 구글 로그인 뒤 AI 자유 질문(하루 무료 3번, 그 뒤 본인 Gemini 키) |

## 3. 폴더 구성

| 폴더 | 내용 |
|---|---|
| `web/` | 웹 화면 (Next.js, Tailwind) |
| `app/` | 앱 화면 (Flutter — 안드로이드 · 크롬) |
| `api/` | 서버 (FastAPI) · 데이터 도구 · 테스트 |
| `supabase/migrations/` | DB 테이블 정의 (SQL, 번호 순서대로 실행) |
| `docs/` | 문서 |
| `dev/` | (선택) Docker 로 띄우는 로컬 DB |

## 4. 다시 열었을 때 실행하는 순서 (튜토리얼)

준비물: Node.js 22 이상 · Python 3.12 이상 · Flutter 3.35 이상 · Supabase 프로젝트.
폴더는 `C:\work\...` 처럼 **영문 경로**에 둡니다. 명령은 모두 **PowerShell** 기준입니다.

### 처음 한 번만 — 설치

```powershell
# 서버
cd api
python -m venv .venv
.venv\Scripts\python.exe -m pip install -r requirements-dev.txt
copy .env.example .env      # .env 를 열어 SUPABASE_URL · SUPABASE_SERVICE_ROLE_KEY · GEMINI_API_KEY 채우기
cd ..

# 웹
cd web
npm install
copy .env.local.example .env.local   # Supabase URL · 공개(anon) 키만. 비밀 키는 넣지 않음
cd ..

# 앱
cd app
flutter pub get
copy env.example.json env.json
cd ..
```

DB 는 Supabase 대시보드 > SQL Editor 에 `supabase/migrations/` 의 SQL 을 001 → 010 순서로 실행합니다.

### 매일 — 켜고 끄기

저장소 맨 위 폴더에서:

```powershell
.\start.ps1    # 서버(8000)와 웹(3000)을 한 번에 켜기 — 이미 켜져 있으면 새로 켜지 않음
.\stop.ps1     # 둘 다 끄기 (VS Code 작업으로 켠 것도 이 프로젝트 것이면 끔)
```

- 켜진 뒤: 웹 http://localhost:3000 · 서버 문서 http://localhost:8000/docs
- 창 없이 뒤에서 돌고, 출력은 `.run` 폴더의 `api.log` · `web.log`(오류는 `*.err.log`)에 남습니다.
- "스크립트를 실행할 수 없습니다"가 나오면 한 번만: `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`
- 터미널에서 직접 켜고 싶으면: `cd api; .venv\Scripts\python.exe -m uvicorn main:app --reload` / `cd web; npm run dev` (끌 때 `Ctrl+C`)

### 앱 (서버를 먼저 켜 둡니다)

```powershell
cd app
flutter run -d chrome --dart-define-from-file=env.json   # 크롬
flutter run --dart-define-from-file=env.json             # 켜 둔 에뮬레이터
```

에뮬레이터 만들기 · 실제 폰 연결은 강사 저장소의 [앱 실행하기](https://github.com/lsy3709/jeju-hanbakwi/blob/main/docs/app-run.md) 를 참고합니다.

### 구글 로그인 켜기

1. Google Cloud Console 에서 OAuth 클라이언트(웹)를 만들고 리디렉션 URI 에 `https://<프로젝트>.supabase.co/auth/v1/callback` 을 넣습니다.
2. Supabase > Authentication > Providers > Google 을 켜고 클라이언트 ID · 비밀을 넣습니다.
3. Supabase > Authentication > URL Configuration 의 Redirect URLs 에 `http://localhost:3000/**` 와 앱 주소 `com.goldmagnet.jeju_hanbakwi://login-callback` 를 추가합니다.

## 5. 검사 명령

```powershell
cd api; .venv\Scripts\python.exe -m pytest -q
cd web; npm run lint; npx tsc --noEmit; npm test; npm run build
cd app; flutter analyze; flutter test
```

## 6. 지키는 규칙

1. 화면(web, app)은 DB · AI · 외부 API 를 직접 부르지 않고 **반드시 서버(api)를 거칩니다.** 구글 로그인만 예외입니다.
2. **비밀 키는 `api/.env` 에만** 둡니다. `.env` · `.env.local` · `env.json` 은 git 에 올리지 않습니다.
3. 자세한 규칙은 [AGENTS.md](AGENTS.md).

## 7. 문서

| 문서 | 내용 |
|---|---|
| [API 명세](docs/api.md) | 서버 주소와 응답 모양 |
| [구조와 설계](docs/architecture.md) | 층 나누기, 자료가 흐르는 길 |
| [화면 · 디자인 기준](docs/design.md) | 디자인 토큰 |
| [배포 안내](docs/deploy.md) | Supabase + Vercel 에 올리는 순서 |
| [앱 스토어 배포 안내](docs/store-release.md) | 구글 플레이 · 앱 스토어 가입 조건 · 비용 · 올리는 순서 |
| [운영과 수정](docs/operations.md) | 올린 뒤 살펴보기, 바꾸는 곳 |
| [체크리스트](docs/CHECKLIST.md) | 확인한 것과 남은 것 |
| [사진 출처](docs/photo-credits.md) | 사진 저작자와 라이선스 |
