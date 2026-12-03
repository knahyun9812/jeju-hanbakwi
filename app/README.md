# 제주 한 바퀴 — 앱 (Flutter)

제주 문화생활(전시 · 팝업 · 축제 · 공연 · 스포츠)을 지도와 목록으로 찾는 앱입니다.
`my-jeju` 브랜치의 웹(`web/`) 화면 — 홈 · 문화생활 목록 · 상세 — 을 앱으로 옮겼습니다. 자료는 모두 서버(`api/`)에서 받습니다.

## 실행 방법

```bash
flutter pub get
cp env.example.json env.json        # Windows PowerShell 은 copy 를 쓰세요
flutter run --dart-define-from-file=env.json                 # 안드로이드 에뮬레이터
flutter run -d chrome --dart-define-from-file=env.json       # 크롬
```

서버(`api/`)가 먼저 켜져 있어야 합니다. 꺼져 있으면 화면에 "불러오지 못했어요" 와 다시 불러오기 버튼이 나옵니다.

## 설정 값 (`env.json`)

- `API_URL`: 서버(FastAPI) 주소. 안드로이드 에뮬레이터에서는 `http://10.0.2.2:8000`, 크롬에서는 `http://localhost:8000` 을 씁니다. (크롬에서 `10.0.2.2` 가 적혀 있으면 알아서 `localhost` 로 바꿉니다.)
- `SUPABASE_URL` · `SUPABASE_ANON_KEY`: 도움말 AI 질문의 구글 로그인용 Supabase 주소 · 공개 키(비밀 키 아님). 비워 두면 로그인만 꺼집니다. Supabase 의 Redirect URLs 에 `com.goldmagnet.jeju_hanbakwi://login-callback` 을 등록해야 앱으로 돌아옵니다.

## 검사 명령

```bash
flutter analyze   # 정적 분석
flutter test      # 단위 · 위젯 테스트
```

## 폴더 안내 (`lib/`)

화면은 "그리기"만, 상태와 데이터 불러오기는 "컨트롤러"가, 계산은 `logic/` 의 순수 함수가 맡습니다.

| 폴더 · 파일 | 하는 일 | 웹에서 같은 일을 하는 곳 |
|---|---|---|
| `main.dart`, `app.dart` | 앱 시작점과 기본 틀(테마, 첫 화면). `app_scope.dart` 는 화면 어디서든 api · 자료 · 탭 이동을 꺼내 쓰는 통로 | `app/layout.tsx` |
| `screens/` | 화면. `home_shell.dart`(하단 탭: 홈 · 문화생활) | `app/` |
| `controllers/` | 화면 상태를 가진 `ChangeNotifier`. `culture_store.dart` 는 홈과 문화생활 탭이 함께 쓰는 목록 · 날씨 | `hooks/` |
| `widgets/` | 여러 화면이 쓰는 작은 위젯 | `components/` |
| `logic/` | 화면 없이 테스트하는 계산(거르기 · 정렬 · 기간 글 · 지도 핀 · 비 소식) | `lib/*.ts` |
| `models/` | 서버 응답 모양(문화생활 · 날씨) | `lib/api.ts` 의 타입 |
| `api/api_client.dart` | 서버와 통하는 **유일한 문**. 화면과 컨트롤러는 http 를 직접 부르지 않음 | `lib/api.ts` |
| `brand.dart`, `theme.dart`, `config.dart` | 서비스 이름 · 문구 / 색 · 모서리 / 설정 값 읽기 | `lib/brand.ts`, `globals.css` |

`logic/` 의 함수는 웹 `lib/*.ts` 와 같은 규칙으로 같은 답을 냅니다. 테스트(`test/logic/`)도 웹 테스트와 같은 경우를 시험합니다.
웹에서 규칙을 바꾸면 앱의 같은 함수도 함께 바꿔 주세요.

## 이걸 바꾸려면 어디를 고치나

| 바꾸고 싶은 것 | 고칠 곳 |
|---|---|
| 서비스 이름, 화면 문구 | `lib/brand.dart` |
| 브랜드 색, 모서리 둥글기 | `lib/theme.dart` (`AppColors`, `AppRadius`) — 값은 이 한 곳에서만 정의 |
| 분류 줄 · 분야 이름 · 특산품 | `lib/logic/festivals.dart` |
| 서버 주소 | `env.json` (`API_URL`). 읽는 곳은 `lib/config.dart` |
| 새 API 메서드 추가 | ① `docs/api.md` 에 주소 · 응답 적기 ② `lib/models/` 에 응답 모양 ③ `lib/api/api_client.dart` 에 메서드 ④ 컨트롤러에서 호출 ⑤ `test/api_client_test.dart` 에 시험 |

전체 설명은 저장소 루트 README 참고.
