# JEJU MOMENT — 제주의 전시 · 공연 · 축제 · 팝업과 "제주다운 곳"을 지도에서 한눈에 찾는 문화생활 서비스

## 목차

1. [소개](#1-소개)
2. [화면](#2-화면)
3. [주소 (웹 · 서버 · 영상 · 포트폴리오)](#3-주소-웹--서버--영상--포트폴리오)
4. [구조 그림 · 쓴 기술](#4-구조-그림--쓴-기술)
5. [내가 바꾼 것](#5-내가-바꾼-것)
6. [배운 점](#6-배운-점)
7. [출처](#7-출처)

부록: [A. 다시 열었을 때 실행하는 순서](#부록-a-다시-열었을-때-실행하는-순서-튜토리얼) · [B. 검사 명령](#부록-b-검사-명령) · [C. 폴더 구성](#부록-c-폴더-구성) · [D. 지키는 규칙](#부록-d-지키는-규칙) · [E. 문서](#부록-e-문서)

## 1. 소개

버거운 일상 속에서 잠깐 문화생활을 누리고 싶어도 행사를 일일이 검색하기는 번거롭고, 한 행사를 다녀온 뒤에야 근처에서 다른 행사가 열렸다는 걸 SNS 로 알고 아쉬웠던 적이 많았습니다.
그래서 **검색 없이 한곳에 모아 보고**, 마음에 든 곳을 **나만의 리스트**에 담아 **동선과 일정을 쉽게** 짤 수 있게 만들었습니다.
웹과 앱이 **같은 서버, 같은 DB** 를 씁니다. (수업 샘플 [lsy3709/jeju-hanbakwi](https://github.com/lsy3709/jeju-hanbakwi) 를 내 주제로 바꾼 `my-jeju` 브랜치)

| 탭 | 하는 일 |
|---|---|
| 홈 | 오늘 날씨 · 비 소식, 지도에 이번 달 행사 핀 |
| 문화생활 | 분야 아홉 칸 → 진행 중 · 곧 시작 · 지난(30일 이내) 칩과 개수 → 작은 카드를 두 장씩 옆으로 넘겨 보기, 상세(포스터 · 공식 정보 · AI 꿀팁) |
| 특별한 제주 | 오일장(오늘 열리는 장) · 오름 · 해수욕장 · 올레길 · 향토음식 · 신화와 박물관 |
| 나만의 리스트 | 가고 싶은 곳(하트) · 다녀온 곳 · 내 캘린더(갈 날 정하기) |
| 도움말 챗봇 | 탭 설명 · 자주 묻는 질문, 구글 로그인 뒤 AI 자유 질문(하루 무료 3번, 그 뒤 본인 Gemini 키) |
| 방문 후기 | 상세 화면 아래 짧은 글 + 감정 이모지 + 제주어 태그(구글 로그인 뒤), 신고 3번이면 숨김 |
| 관리자 (`/admin`, 웹) | 사용자 이용 정지 · 행사와 특별한 제주 추가 · 수정 · 숨김 · 후기 숨김, 「AI 에게 시키기」(말 → 미리보기 → 고른 줄만 적용). [관리자 안내](docs/admin-guide.md) |

## 2. 화면

웹(왼쪽)과 앱(오른쪽)은 같은 서버의 같은 데이터를 보여 줍니다. 그림은 실제 실행 화면입니다.

| 웹 · 홈 | 웹 · 문화생활 |
|---|---|
| <img src="portfolio/screens/web_home.png" alt="웹 홈 화면" width="420"> | <img src="portfolio/screens/web_culture.png" alt="웹 문화생활 화면" width="420"> |

| 웹 · 특별한 제주 | 웹 · 나만의 리스트 |
|---|---|
| <img src="portfolio/screens/web_special.png" alt="웹 특별한 제주 화면" width="420"> | <img src="portfolio/screens/web_my.png" alt="웹 나만의 리스트 화면" width="420"> |

| 앱 · 홈 | 앱 · 특별한 제주 |
|---|---|
| <img src="portfolio/screens/app_home.png" alt="앱 홈 화면" width="200"> | <img src="portfolio/screens/app_special.png" alt="앱 특별한 제주 화면" width="200"> |

## 3. 주소 (웹 · 서버 · 영상 · 포트폴리오)

| 무엇 | 주소 |
|---|---|
| 웹 (Vercel) | <https://jeju-hanbakwi-ten.vercel.app/> |
| 서버 (Vercel) | <https://jeju-hanbakwi-api-three.vercel.app/health> — 주소 설명서(`/docs`)는 보안상 로컬에서만 보입니다 |
| 소개 영상 (2분 33초, 2560×1440, 발표 PPT 7장 · TTS 음성 해설 · 자막) | [portfolio/jeju_moment_intro.mp4](portfolio/jeju_moment_intro.mp4) |
| 웹 시연 영상 (1분 33초, 1920×1080, 소리 없음 — 배포 사이트를 홈 → 문화생활 → 특별한 제주 → 나만의 리스트 → 도움말 순서로 녹화) | [portfolio/demo_web.mp4](portfolio/demo_web.mp4) |
| 앱 시연 영상 (1분 10초, 720×1600, 소리 없음 — 안드로이드 에뮬레이터에서 같은 순서로 녹화) | [portfolio/demo_app.mp4](portfolio/demo_app.mp4) |
| 발표 PPT (7장: 한 줄 소개 · 풀려는 문제 · 시연 화면 · 구조 · 내가 한 일 · 막힌 것과 해결 · 다음 계획) | [portfolio/jeju_moment_portfolio.pptx](portfolio/jeju_moment_portfolio.pptx) · [GitHub 에서 보기](https://github.com/knahyun9812/jeju-hanbakwi/blob/my-jeju/portfolio/jeju_moment_portfolio.pptx) |
| 노션 포트폴리오 (한 장 정리) | <https://rapid-fender-c34.notion.site/JEJU-MOMENT-430287e9d1f0800abceffb170cc20d44> |
| 웹 주소 QR 코드 | [portfolio/qr_web.png](portfolio/qr_web.png) |

<img src="portfolio/qr_web.png" alt="웹 배포 주소로 가는 QR 코드" width="180">

- ✅ **최종 배포 (2026-12-08)**: 웹 · 서버 모두 `my-jeju` 최신으로 올리고, 「특별한 제주」 `/local` · 문화생활 칩 개수 · 보안 설정을 배포 사이트에서 확인했습니다. 자세한 것은 [인수인계](docs/HANDOFF.md).
- ⏳ **영상**: 영상 속 화면은 PowerPoint 로 내보낸 발표 PPT(7장) 그대로입니다. 음성(edge-tts 「SunHi」)은 길이 · 소리 크기만 확인했고, 처음부터 끝까지 귀로 듣지는 못했습니다.
- ⏳ **앱 배포 주소**: 앱은 아직 스토어에 올리지 않았습니다. 올리는 방법은 [앱 스토어 배포 안내](docs/store-release.md).

## 4. 구조 그림 · 쓴 기술

```
[web  Next.js ] ─┐
                 ├─→ [api  FastAPI] ─┬─ Supabase ── PostgreSQL (행사 · 특별한 제주 · 후기 · 관리)
[app  Flutter ] ─┘   routers → services → repo.py   └─ 구글 로그인(화면이 직접, 이것만 예외)
                                     │
                                     ├─ Gemini ─────── AI 꿀팁 · 도움말 챗봇 · 관리자 AI
                                     ├─ Open-Meteo ─── 날씨
                                     └─ 공공데이터 ──── api/tools 가 미리 가져와 SQL 로 DB 에 넣음
```

- 화면(web, app)은 DB · AI · 외부 API 를 직접 부르지 않고 **서버 주소만** 부릅니다.
- 서버는 층을 지킵니다: `routers/`(주소) → `services/`(일) → `repo.py`(DB). 자세한 것은 [구조와 설계](docs/architecture.md).

**쓴 기술**

| 부분 | 기술 |
|---|---|
| 웹 | Next.js 16 · React 19 · TypeScript · Tailwind CSS 4 · Leaflet(지도) · Vitest(테스트) |
| 앱 | Flutter(Dart) · flutter_map(지도) · geolocator(내 위치) · shared_preferences(휴대폰 저장) |
| 서버 | Python · FastAPI · pytest(테스트) |
| DB · 로그인 | Supabase(PostgreSQL · RLS · 구글 로그인) |
| AI · 외부 자료 | Google Gemini(AI 꿀팁 · 도움말 · 관리자 AI) · Open-Meteo(날씨) · 공공데이터포털 · 제주특별자치도 OpenAPI |
| 배포 | Vercel(웹 · 서버 따로) |
| 함께 쓴 도구 | Claude Code(설계 · 코드 · 테스트 · 문서를 함께 작업, 커밋마다 확인한 것을 기록) |

## 5. 내가 바꾼 것

강사 원본 [lsy3709/jeju-hanbakwi](https://github.com/lsy3709/jeju-hanbakwi) 의 `main`(제주 여행 일정을 짜 주는 AI 플래너)과 비교해, `my-jeju` 에서 209개 커밋으로 바꾼 것입니다. 근거는 `git log main..my-jeju` 입니다.

| 바꾼 것 | 내용 |
|---|---|
| 주제 | 관광지 · 맛집 AI 일정 플래너 → **제주 문화생활**(전시 · 공연 · 축제 · 팝업 · 스포츠 · 문화공간). 이름도 JEJU MOMENT 로 |
| 데이터 | 샘플 관광지 대신 공공데이터로 행사 · 문화공간을 채움(`api/tools/*_seed.py`), 분야 아홉 칸(genre) · 분야별 색 |
| 화면 | 첫 화면 하나로(표지 → 조건 · 날씨 → 지도 → 분야 3 × 3), 제주 지도 그림 · 읍면동 경계, 바탕 그라데이션 |
| 특별한 제주 | 오일장(오늘 열리는 장 계산) · 오름 · 해수욕장 · 올레길 · 향토음식 · 신화와 박물관 203곳, `GET /local` · `/local/{id}` |
| 나만의 리스트 | 가고 싶은 곳(하트) · 다녀온 곳 · 담은 곳 지도 · 내 캘린더(갈 날 정하기) |
| 도움말 챗봇 | 탭 설명 · FAQ 정해 둔 답, 구글 로그인 뒤 AI 자유 질문(하루 무료 3번 · 본인 키 · Google 검색 근거) |
| 개인정보 | 처리방침 화면 · 로그인 전 수집 · 이용 동의 창(웹 · 앱, 학습용 초안) |
| 방문 후기 · 관리자 | 후기(감정 · 제주어 태그 · 신고), 관리자 화면 `/admin` 과 말로 시키는 관리자 AI(미리보기 뒤 적용) |
| 목록 나눠 받기 | `/festivals` · `/local` · `/reviews` · `/spots` 를 커서 방식으로 20개씩, 화면에 「더 보기」 |
| 로그인 단추 | 웹 머리줄 · 앱 홈 표지에 「로그인 · 로그아웃」, 로그인하면 이메일 앞 두 글자만 「xx** 님」. 앱이 돌아올 주소의 밑줄 문제를 찾아 고쳐 웹 · 앱 모두 구글 로그인 확인 |
| 보안 | OWASP 기준 진단 뒤 배포 서버 `/docs` 숨기기 · 웹 보안 헤더 · 앱 출시 키 서명 준비. 결과는 [인수인계](docs/HANDOFF.md) |
| 실행 · 문서 | `start.ps1` / `stop.ps1`, 앱 스토어 배포 안내, 포트폴리오 PPT · 영상 |

## 6. 배운 점

**막혔던 것과 푼 방법**
- 「특별한 제주」 탭이 갑자기 실행되지 않았습니다. 강사님께 도움을 요청해 원인을 찾아보니 서버 쪽 설정(API 키)이 빠져 있었습니다. Supabase에 필요한 파일(테이블)을 만들어 넣자 원래대로 돌아왔습니다.

**웹과 앱을 같은 서버로 만들면서**
- 좋았던 점: 웹과 앱이 한 서버에 연동되어 있어 기획과 관리가 편했습니다.
- 힘들었던 점: 연동된 만큼 오류도 함께 생겼습니다. 상황에 맞게 Claude 토큰을 나눠 쓰면서 하나씩 고쳐 적용했습니다.

**다시 만든다면**
- 정보량이 부족하다고 느꼈습니다. 팝업은 공공데이터 포털에 나와 있지 않아 샘플 데이터로 만들었습니다.
- 공항에서 볼 수 있는 디즈니 · 아베베 팝업, 중문에서 열렸던 포켓몬 팝업 같은 실제 정보를 담고 싶었습니다. 다만 회사마다 따로 모아야 해서 한계가 있었습니다.

## 7. 출처

| 쓴 것 | 출처 · 조건 |
|---|---|
| 강사 원본 | [lsy3709/jeju-hanbakwi](https://github.com/lsy3709/jeju-hanbakwi) — 수업 샘플, 이 저장소의 `my-jeju` 는 여기서 갈라져 나온 것 |
| 지역축제 · 스포츠 행사 | 공공데이터포털 [전국문화축제표준데이터](https://www.data.go.kr/data/15013104/standard.do) (이용허락범위 제한 없음) |
| 전시 · 공연 | 제주특별자치도 OpenAPI — 제주문화예술진흥원 공연/전시, 제주돌문화공원 전시, 제주놀다 전시문화행사정보 |
| 문화공간 | 전국도서관표준데이터 · 한국문화정보원 전국 아동서점 상세운영정보 · 제주놀다 행사 장소 |
| 특별한 제주 | 제주특별자치도 올레코스현황(15043496) · 향토음식업소 지정 현황(15110846) · 제주오름 요약설명(15096996) · 서귀포시 이용가능 오름(3082952) · 해수욕장현황(15056354) 외 — 자세한 것은 [plan-special-jeju.md](docs/plan-special-jeju.md) |
| 지도 읍면동 경계 | 통계청 SGIS(공공누리 제1유형) · 가공 [vuski/admdongkor](https://github.com/vuski/admdongkor) (CC BY 4.0) |
| 날씨 | [Open-Meteo](https://open-meteo.com/) (키 필요 없음) |
| 샘플 사진 | 위키미디어 공용, 사진마다 라이선스가 다름 — [사진 출처](docs/photo-credits.md) |
| 팝업 | 공공데이터에 없어 화면 확인용으로 지어낸 **샘플**(이름 끝에 "(샘플)") |

## 부록 A. 다시 열었을 때 실행하는 순서 (튜토리얼)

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

DB 는 Supabase 대시보드 > SQL Editor 에 `supabase/migrations/` 의 SQL 을 001 → 010 순서로 실행하고, 이어서 `supabase/seed_*.sql` 로 데이터를 넣습니다. (특별한 제주는 `seed_local.sql`)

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
3. Supabase > Authentication > URL Configuration 의 Redirect URLs 에 `http://localhost:3000/**` 와 앱 주소 `com.goldmagnet.jejuhanbakwi://login-callback` 를 추가합니다.

## 부록 B. 검사 명령

```powershell
cd api; .venv\Scripts\python.exe -m pytest -q
cd web; npm run lint; npx tsc --noEmit; npm test; npm run build
cd app; flutter analyze; flutter test
```

## 부록 C. 폴더 구성

| 폴더 | 내용 |
|---|---|
| `web/` | 웹 화면 (Next.js, Tailwind) |
| `app/` | 앱 화면 (Flutter — 안드로이드 · 크롬) |
| `api/` | 서버 (FastAPI) · 데이터 도구 · 테스트 |
| `supabase/` | DB 테이블 정의(`migrations/`)와 데이터(`seed_*.sql`) |
| `docs/` | 문서 |
| `portfolio/` | PPT · 영상 · QR · 화면 그림 |
| `dev/` | (선택) Docker 로 띄우는 로컬 DB |

## 부록 D. 지키는 규칙

1. 화면(web, app)은 DB · AI · 외부 API 를 직접 부르지 않고 **반드시 서버(api)를 거칩니다.** 구글 로그인만 예외입니다.
2. **비밀 키는 `api/.env` 에만** 둡니다. `.env` · `.env.local` · `env.json` 은 git 에 올리지 않습니다.
3. 자세한 규칙은 [AGENTS.md](AGENTS.md).

## 부록 E. 문서

| 문서 | 내용 |
|---|---|
| [API 명세](docs/api.md) | 서버 주소와 응답 모양 |
| [구조와 설계](docs/architecture.md) | 층 나누기, 자료가 흐르는 길 |
| [화면 · 디자인 기준](docs/design.md) | 디자인 토큰 |
| [배포 안내](docs/deploy.md) | Supabase + Vercel 에 올리는 순서 |
| [앱 스토어 배포 안내](docs/store-release.md) | 구글 플레이 · 앱 스토어 가입 조건 · 비용 · 올리는 순서 |
| [운영과 수정](docs/operations.md) | 올린 뒤 살펴보기, 바꾸는 곳 |
| [체크리스트](docs/CHECKLIST.md) | 확인한 것과 남은 것 |
| [인수인계](docs/HANDOFF.md) | 지금 상태 · 최근 작업 · 보안 진단 · 남은 일 (2026-12-08) |
| [사진 출처](docs/photo-credits.md) | 사진 저작자와 라이선스 |
