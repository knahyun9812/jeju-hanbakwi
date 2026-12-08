# 인수인계 — 제주 한 바퀴 (2026-12-08 기준)

다음 사람(또는 다음 작업 세션)이 이 문서 하나로 지금 상태를 알고 이어서 일할 수 있게 정리했습니다.
기능마다 무엇을 어떻게 확인했는지는 [CHECKLIST.md](CHECKLIST.md) 의 표(맨 위가 최신)에 있습니다.

## 1. 지금 상태 한눈에

| 항목 | 상태 |
|---|---|
| 브랜치 | `my-jeju` (원격 `knahyun9812/jeju-hanbakwi`에 푸시됨) |
| 서버 테스트 | `pytest` 240개 통과 |
| 웹 검사 | `lint` · `tsc` · `npm test` 219개 · `build` 통과 |
| 앱 검사 | `flutter analyze` 오류 · 경고 0(이전부터 있던 deprecated 안내만) · `flutter test` 221개 통과 |
| 배포 | ✅ **12-08 최종 배포 완료** — 서버 `785c985`(Gemini 기본 모델), 웹 `cdc6ed6`(머리줄 로그인 단추). Vercel Create Deployment → Production |
| 로그인 | ✅ 웹(배포 사이트) · 앱(에뮬레이터) 모두 구글 로그인이 끝까지 됨(사용자 확인) |
| 자동 배포 | 꺼 둠(`api/vercel.json` · `web/vercel.json` 의 `git.deploymentEnabled: false`). 배포는 [deploy.md](deploy.md) 의 수동 방법으로 |

- 웹: <https://jeju-hanbakwi-ten.vercel.app/>
- 서버: <https://jeju-hanbakwi-api-three.vercel.app/health>

## 2. 최근 작업 내역 (12-07 ~ 12-08)

서버 · 웹 · 앱은 따로 커밋했습니다. 자세한 확인 내용은 각 커밋 메시지와 CHECKLIST 에 있습니다.

| 날짜 | 무엇 | 커밋 |
|---|---|---|
| 12-07 | 목록 주소를 커서 방식으로 나눠 주기(/festivals · /local · /reviews · /spots), 화면에 「더 보기」 | 97f8a43 · 05d9b89 · 0461f92 · 4700d5b |
| 12-07 | 관리자 모드(사용자 정지 · 여행지 추가 · 수정 · 숨김 · 후기 숨김)와 웹 /admin | 878928a · 20e6d00 |
| 12-07 | 관리자 「AI 에게 시키기」(말 → 미리보기 → 고른 줄만 적용) | 4e81a3e · 177e01b · f437683 |
| 12-07 | 홈 바탕 그림 · 표지 · 「특별한 제주」 칸 · 아이콘 정리 | 39592c7 ~ 974fd80 |
| 12-07 | 푸시해도 Vercel 이 자동 배포하지 않게 끄기 | 27b0db7 |
| 12-07~08 | 문화생활 상태 칩(진행 중 · 곧 시작 · 지난), 칩 옆 개수, 「지난」은 30일 이내만 | 9c9b40c · d535ec7 · 7b9305f · 992f980 · 888868f · e7539db |
| 12-08 | 문화생활 카드를 작게(한 장에 위아래 두 개) · 양옆 화살표로 넘기기 | cd5e7bb · e9d91b9 · f77ba59 · 0f19f6f |
| 12-08 | 진짜 Supabase 에 문화공간 34곳 넣음(사용자가 SQL Editor 에서 실행) | 1f002f5 |
| 12-08 | 보안 진단 후 수정 3건(아래 3장) | 949eece · 16c60a3 · 2e2e74b |
| 12-08 | 최종 배포 · Gemini 키와 모델(`gemini-flash-lite-latest`) · 배포 웹 로그인 켜기 | 7e12a11 · bd8e2a9 · 785c985 · 3ed50a7 |
| 12-08 | 스크린샷 6장 새로 · README 정리 | bf8e197 · 00e6ee3 |
| 12-08 | 웹: 머리줄 오른쪽 「로그인 · 로그아웃」 단추(어느 화면에서나), 로그인하면 「xx** 님」(이메일 앞 두 글자만) | 830a93f |
| 12-08 | 앱: 홈 표지 로고 오른쪽 같은 단추 | 5c4a1e1 |
| 12-08 | 앱: 로그인 뒤 돌아올 주소를 `com.goldmagnet.jejuhanbakwi://login-callback` 로(주소 맨 앞에는 밑줄을 쓸 수 없어 Supabase 가 거절) | 4a36e2f |
| 12-08 | 웹 로그인 단추 배포 · 앱 로그인 끝까지 확인 | cdc6ed6 · 29f5378 |

## 3. 보안 진단 (OWASP Top 10:2025 · Mobile Top 10:2024)

코드를 훑어 진단했습니다. 위험도 「상」은 없었습니다.

**잘 되어 있는 것**
- 비밀 키가 git 기록 어디에도 없습니다.
- 로그인 주소는 서버가 토큰으로 본인을 확인합니다.
- 후기 수정 · 삭제에는 늘 `user_id` 조건이 붙습니다.
- 관리자인지는 서버 환경변수 `ADMIN_EMAILS` 로 확인합니다.
- DB 표는 RLS 를 켜 두었고 공개 키의 권한을 회수했습니다.
- 오류 내용은 밖에 보이지 않습니다.
- SQL 인젝션과 XSS 흔적이 없습니다.

| 번호 | 항목 | 위치 | 위험도 | 조치 |
|---|---|---|---|---|
| 1 | A02 로컬 서버가 진짜 DB 에 관리자 키로 연결 | `api/.env` | 중 → 하 | **그대로 두기로 함**(촬영 · 마무리에 로그인 · 후기 · 관리자가 필요하고, Docker DB 에는 로그인과 010~012 표가 없음). 아래 4장의 규칙을 지킴 |
| 2 | A02 배포 서버의 `/docs` 공개 | `api/main.py` | 중 | ✅ 고침(949eece). Vercel 이 넣는 `VERCEL=1` 이 있으면 `/docs` · `/redoc` · `/openapi.json` 을 끔. ✅ 배포 서버에서 셋 다 404 확인 |
| 3 | A02 웹 보안 헤더 없음(클릭재킹 등) | `web/next.config.ts` | 중 | ✅ 고침(16c60a3). 헤더 5개(`src/lib/securityHeaders.ts`). 스크립트를 막는 엄격한 CSP 는 화면이 깨질 수 있어 넣지 않음. ✅ 배포 사이트 응답에 헤더 5개 확인 |
| 4 | M7 · M8 출시 APK 를 개발용(debug) 키로 서명 | `app/android/app/build.gradle.kts` | 중 | ✅ 고침(2e2e74b). `android/key.properties` 가 있으면 출시 키로 서명. ⏳ 진짜 키는 사용자가 직접 만들어야 함(비밀번호 입력, [deploy.md](deploy.md)) |
| 5 | M9 본인 Gemini 키를 그대로 저장 | `help_ai_controller.dart:27` · `useHelpAi.ts:23` | 하 | 남김 |
| 6 | A03 개발 도구 취약점(cross-spawn · minimatch) | `web/package-lock.json` | 하 | 남김. 배포물에는 영향 없음(`npm audit --omit=dev` 0건). `npm audit fix` 로 정리 가능 |
| 7 | A03 서버 라이브러리 버전 고정 안 됨 | `api/requirements.txt` | 하 | 남김 |
| 8 | A06 AI 무료 횟수를 동시에 누르면 3번을 넘길 수 있음 | `api/repo.py:107` | 하 | 남김 |
| 9 | A06 AI 꿀팁은 로그인 없이 서버 키로(행사마다 한 번만 만들고 저장) | `api/routers/festivals.py:74` | 하 | 남김 |
| 10 | A01 계정 여러 개로 신고 3번 → 남의 후기 숨김 | `api/services/reviews.py:14` | 하 | 남김(관리자가 다시 보이게 할 수 있음) |
| 11 | A02 배포 서버도 localhost 요청 허용 | `api/main.py` CORS | 하 | 남김 |

**로그인 단추를 더한 뒤 다시 본 것(12-08)** — 전체 점검을 다시 할 만큼 바뀐 것은 없습니다(서버 주소 · DB · 비밀 키는 그대로).
- 화면에는 이메일 앞 두 글자 + `**` 만 보입니다(서버 후기 작성자 이름과 같은 규칙).
- 서버 권한은 그대로 `get_current_user` 로 확인합니다. 단추가 생겨도 권한은 넓어지지 않습니다.
- 앱이 돌아올 주소는 다른 앱이 가로챌 수 있지만, Supabase 앱 라이브러리가 기본으로 PKCE 를 써서 가로챈 코드만으로는 로그인할 수 없습니다.
- Supabase → Authentication → URL Configuration 의 **Redirect URLs** 는 아래 셋만 둡니다. `https://*.vercel.app/**` 처럼 넓은 주소는 넣지 않습니다.
  - `http://localhost:3000/**`
  - `https://jeju-hanbakwi-ten.vercel.app/**` (12-08 사용자가 추가 — 로그인 뒤 보던 화면으로 돌아옴)
  - `com.goldmagnet.jejuhanbakwi://login-callback` (12-08 사용자가 추가 — 앱으로 돌아옴)

## 4. 꼭 알아야 할 로컬 환경

- **로컬 서버(`api/.env`)는 진짜 Supabase 를 씁니다.** 로컬 화면에서 한 쓰기는 배포 사이트에도 그대로 반영됩니다.
  - 지키는 규칙:
    - 촬영 전에 `reviews` 표를 CSV 로 백업합니다.
    - 연습용 후기는 쓰고 나서 지웁니다.
    - 관리자 AI 는 미리보기까지만 보여 줍니다.
  - 관광지 · 행사 · 문화공간 같은 기본 자료는 `supabase/seed_*.sql` 로 다시 넣을 수 있습니다. 사용자가 쓴 후기는 되돌릴 수 없습니다.
  - 프로젝트가 끝나면 service_role 키를 새로 발급하고, `api/.env` 와 Vercel 환경변수를 바꿉니다.
- `pytest` 는 가짜 DB(`tests/fakes.py`)만 씁니다. 진짜 DB 를 건드리지 않습니다.
- 서버와 웹을 켜고 끄는 명령은 `.\start.ps1` · `.\stop.ps1` 입니다. `npm run build` 는 껐을 때만 실행합니다(켜 둔 dev 서버와 충돌).
- 앱 실행:
  - 에뮬레이터 `Medium_Phone_API_37.0` 을 켠 뒤 `flutter run -d emulator-5554 --dart-define-from-file=env.json` 로 실행합니다.
  - `app/env.json` 에는 `API_URL` · `SUPABASE_URL` · `SUPABASE_ANON_KEY`(공개 키, `web/.env.local` 과 같은 값)가 있습니다. git 에는 올리지 않습니다.
  - 에뮬레이터 크롬에서 구글 로그인을 마치면 앱으로 돌아옵니다. `localhost:3000` 으로 가면 Redirect URLs 에 앱 주소가 빠진 것입니다.
- `dart format` 은 쓰지 않습니다. 기본 80칸으로 관계없는 줄까지 바꿉니다.

## 5. 남은 일 (순서대로)

1. ~~최종 배포~~ ✅ 12-08 완료. 확인한 것:
   - 서버 `/docs` · `/redoc` · `/openapi.json` 404
   - `/health` · `/festivals` · `/local` · `/reviews/options` 200
   - `counts` 나옴(진행 중 61 · 곧 시작 83 · 지난 8)
   - `/admin/whoami` 로그인 없이 401
   - 웹 보안 헤더 5개, 문화생활 화면(칩 개수 · 카드 묶음) 정상
   - ⏳ 로그인한 뒤 관리자 화면 · 후기 쓰기는 직접 로그인해 확인해야 함
   - ✅ Vercel 서버에 `GEMINI_API_KEY`(Secret) · `GEMINI_MODEL=gemini-flash-lite-latest`(Config)를 넣고 Redeploy. 배포 서버에서 AI 꿀팁을 새로 만들어 저장하는 것까지 확인
     - 예전 코드 기본값 `gemini-2.5-flash` 는 지금 Gemini 가 404(없음)로 돌려줍니다. ✅ `api/config.py` 기본값을 `gemini-flash-lite-latest` 로 바꿔서, `GEMINI_MODEL` 을 빠뜨려도 동작합니다
     - Vercel 은 환경변수 이름의 대소문자를 구분합니다. 처음에 소문자로 저장돼 지우고 대문자로 다시 넣었습니다
     - ⏳ 도움말 AI · 관리자 AI 는 같은 키 · 모델을 쓰지만 로그인해야 해서 직접 확인 못 함
   - ✅ 배포 웹 로그인: Vercel 웹 프로젝트에 `NEXT_PUBLIC_SUPABASE_URL` · `NEXT_PUBLIC_SUPABASE_ANON_KEY` 가 없어 로그인 버튼이 꺼져 있었음 → 두 값을 넣고(키는 사용자가 직접) 00e6ee3 로 다시 배포. 배포 화면 코드에 Supabase 주소가 들어간 것 · 도움말에 「구글로 로그인」 버튼이 보이는 것 확인
     - ✅ 사용자가 배포 사이트에서 구글 로그인 끝까지 확인. Redirect URLs 에 배포 주소도 추가함
   - ✅ 웹 머리줄 로그인 단추 배포(cdc6ed6). 배포 사이트에서 단추로 로그인되는 것 사용자 확인
2. ~~새 스크린샷~~ ✅ 12-08 `portfolio/screens/` 6장 교체(웹 1280×720 은 배포 사이트를 헤드리스 크롬으로, 앱 390 폭은 에뮬레이터). 나만의 리스트는 진행 중 행사 4곳을 즐겨찾기에 넣고 찍음
3. ~~문서 정리~~ ✅ 12-08 README: `/local` 500 ⏳ 지우고 최종 배포 줄로, 탭 표에 방문 후기 · 관리자, 문화생활 설명(칩 · 카드 묶음), 구조 그림 DB 내용, 「내가 바꾼 것」 커밋 수(189)와 후기 · 관리자 · 나눠 받기 · 보안 줄. 「6. 배운 점」은 본인 글이라 손대지 않음
4. **발표 자료(PPT)**와 **소개 영상**을 다시 만듭니다.
5. (선택)
   - ~~앱 구글 로그인~~ ✅ 12-08 `env.json` 에 공개 값을 넣고, 에뮬레이터에서 끝까지 로그인 확인
   - 진짜 출시 키를 만듭니다.
   - 3장의 「하」 항목을 정리합니다.

## 6. 확인 명령 모음

```powershell
cd api; .venv\Scripts\python -m pytest -q; cd ..
cd web; npm run lint; npx tsc --noEmit; npm test; cd ..
cd app; flutter analyze; flutter test; cd ..
curl.exe -s -o NUL -w "%{http_code}" https://jeju-hanbakwi-api-three.vercel.app/docs
curl.exe -sI https://jeju-hanbakwi-ten.vercel.app/ | findstr /i "frame content-type-options referrer permissions"
```

마지막 두 줄은 최종 배포 뒤에만 의미가 있습니다. `/docs` 는 404, 헤더는 4줄 이상 나와야 합니다.
