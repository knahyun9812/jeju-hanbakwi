# JEJU MOMENT — 제주 문화생활을 지도에서 한눈에

> 제주의 전시 · 공연 · 축제 · 팝업과 "제주다운 곳"을 검색 없이 한곳에서 보고, 나만의 리스트로 동선과 일정을 짜는 웹 · 앱 서비스

## 🔗 링크 모음

| 무엇 | 주소 |
|---|---|
| 웹 (배포) | https://jeju-hanbakwi-ten.vercel.app |
| GitHub | https://github.com/knahyun9812/jeju-hanbakwi |
| 시연 영상 (2분 33초) | https://github.com/knahyun9812/jeju-hanbakwi/blob/my-jeju/portfolio/jeju_moment_intro.mp4 |
| 웹 시연 녹화 (1분 33초) | https://github.com/knahyun9812/jeju-hanbakwi/blob/my-jeju/portfolio/demo_web.mp4 |
| 앱 시연 녹화 (1분 10초) | https://github.com/knahyun9812/jeju-hanbakwi/blob/my-jeju/portfolio/demo_app.mp4 |
| 발표 PPT (7장) | https://github.com/knahyun9812/jeju-hanbakwi/blob/my-jeju/portfolio/jeju_moment_portfolio.pptx |

---

## 1. 왜 만들었나

- 바쁜 일상 속에서 잠깐 문화생활을 누리고 싶어도, 행사를 하나하나 검색하기는 번거로웠습니다.
- 한 행사를 다녀온 뒤에야 근처에서 다른 행사가 열렸다는 걸 SNS 로 알고 아쉬웠던 적이 많았습니다.
- 그래서 **검색 없이 한곳에 모아 보고**, 마음에 든 곳을 **나만의 리스트**에 담아 **동선과 일정을 쉽게** 짤 수 있게 만들었습니다.

## 2. 무엇을 만들었나

| 화면 | 하는 일 |
|---|---|
| 홈 | 오늘 날씨 · 비 소식, 지도에 이번 달 행사 핀 |
| 문화생활 | 분야 아홉 칸 → 진행 중 · 곧 시작 · 지난 칩 → 카드를 옆으로 넘겨 보기, 상세(포스터 · 공식 정보 · AI 꿀팁) |
| 특별한 제주 | 오일장(오늘 열리는 장) · 오름 · 해수욕장 · 올레길 · 향토음식 · 신화와 박물관 |
| 나만의 리스트 | 가고 싶은 곳(하트) · 다녀온 곳 · 내 캘린더(갈 날 정하기) |
| 도움말 챗봇 | 자주 묻는 질문, 구글 로그인 뒤 AI 자유 질문 |
| 방문 후기 | 짧은 글 + 감정 이모지 + 제주어 태그, 신고 3번이면 숨김 |
| 관리자 (웹) | 행사 추가 · 수정 · 숨김, 후기 숨김, 말로 시키는 「관리자 AI」(미리보기 뒤 적용) |

![웹 홈](https://raw.githubusercontent.com/knahyun9812/jeju-hanbakwi/my-jeju/portfolio/screens/web_home.png)

![웹 문화생활](https://raw.githubusercontent.com/knahyun9812/jeju-hanbakwi/my-jeju/portfolio/screens/web_culture.png)

![앱 홈](https://raw.githubusercontent.com/knahyun9812/jeju-hanbakwi/my-jeju/portfolio/screens/app_home.png)

## 3. 어떻게 만들었나

```
[웹  Next.js ] ─┐
                ├─→ [서버  FastAPI] ─┬─ Supabase (PostgreSQL · 구글 로그인)
[앱  Flutter ] ─┘                    ├─ Gemini (AI 꿀팁 · 챗봇 · 관리자 AI)
                                     ├─ Open-Meteo (날씨)
                                     └─ 공공데이터 (행사 · 문화공간 · 특별한 제주)
```

- 웹과 앱이 **같은 서버, 같은 DB** 를 씁니다. 화면은 DB · AI 를 직접 부르지 않고 서버 주소만 부릅니다.
- 쓴 기술: Next.js · React · TypeScript · Tailwind CSS / Flutter(Dart) / Python · FastAPI / Supabase / Google Gemini / Vercel
- 수업 샘플(제주 여행 일정 AI 플래너)을 **제주 문화생활** 주제로 바꿨습니다. 데이터는 공공데이터포털 · 제주특별자치도 OpenAPI 로 채웠습니다.
- Claude Code 와 함께 기능 하나씩 진행했습니다(기획 → 개발 → 단위 테스트 → 실제 실행 · 화면 확인 → 커밋).

## 4. 결과

- 웹 · 서버를 Vercel 에 배포했고, 웹과 앱 모두 구글 로그인까지 확인했습니다.
- 내 브랜치에서 210개가 넘는 커밋, 자동 테스트 680개 통과(서버 240 · 웹 219 · 앱 221).
- 보안 점검(OWASP 기준)에서 위험도 「상」 0건. 「중」 4건 중 3건(배포 서버 설명서 숨기기 · 웹 보안 헤더 · 앱 출시 키 서명 준비)을 고치고, 1건(로컬 서버가 실제 DB 사용)은 지킬 규칙을 정해 그대로 두었습니다.
- 앱은 아직 스토어에 올리지 않았습니다.

## 5. 배운 점

**막혔던 것과 푼 방법**
- 「특별한 제주」 탭이 갑자기 실행되지 않았습니다. 원인은 서버 쪽 설정이 빠진 것이었고, Supabase 에 필요한 테이블을 만들어 넣자 원래대로 돌아왔습니다.

**웹과 앱을 같은 서버로 만들면서**
- 좋았던 점: 한 서버에 연동되어 있어 기획과 관리가 편했습니다.
- 힘들었던 점: 연동된 만큼 오류도 함께 생겼습니다. 하나씩 고쳐 적용했습니다.

**다시 만든다면**
- 팝업은 공공데이터에 없어 샘플로 만들었습니다. 공항 · 중문에서 열렸던 실제 팝업 정보를 담고 싶었지만, 회사마다 따로 모아야 해서 한계가 있었습니다.
