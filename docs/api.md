# API 명세 — 제주 한 바퀴

웹(Next.js)과 앱(Flutter)이 함께 쓰는 약속입니다. 서버(FastAPI)는 이 문서대로 응답합니다.

- 로컬 주소: `http://localhost:8000` (안드로이드 에뮬레이터에서는 `http://10.0.2.2:8000`)
- 직접 눌러 보기: `http://localhost:8000/docs`
- 모든 응답은 JSON, 오류는 `{ "detail": "설명" }`
- 로그인이 필요한 주소는 `Authorization: Bearer <Supabase 액세스 토큰>` 헤더가 있어야 하고, 없거나 틀리면 `401`

## 자료 모양

### Spot (관광지)

```json
{
  "id": 1,
  "title": "성산일출봉",
  "category": "관광지",
  "area": "동부",
  "address": "제주특별자치도 서귀포시 성산읍 일출로 284-12",
  "lat": 33.4581,
  "lng": 126.9426,
  "image_url": null,
  "image_credit": null,
  "image_source_url": null,
  "overview": "긴 소개 글",
  "one_liner": "한 줄 소개",
  "theme_tags": ["오름", "바다", "사진"],
  "indoor": false
}
```

- `image_url` 은 `null` 일 수 있습니다(화면은 대체 그림을 보여 줍니다). 값이 있으면 항상 `http` 로 시작하는 완성된 주소입니다. 우리 서버에 있는 사진은 요청이 들어온 서버 주소가 앞에 붙어 옵니다(예: `http://localhost:8000/photos/S001.jpg`, 에뮬레이터에서는 `http://10.0.2.2:8000/photos/S001.jpg`).
- `image_credit` 은 사진의 저작자와 라이선스입니다(예: `"홍길동 · CC BY-SA 4.0"`). 값이 있으면 **상세 화면의 사진 아래에 반드시 보여 줍니다.** `image_source_url` 이 있으면 그 글자를 원본 쪽으로 가는 링크로 만듭니다. 둘 다 `null` 일 수 있습니다.
- `category`: 관광지 · 문화시설 · 축제 · 레포츠 · 쇼핑 · 음식점
- `area`: 제주시 · 서귀포시 · 동부 · 서부

### Festival (제주 문화생활: 축제 · 팝업 · 전시 · 공연 — 내 주제)

```json
{
  "id": "canola",
  "kind": "festival",
  "genre": "festival",
  "icon": "flower",
  "name": "서귀포 유채꽃축제",
  "region": "서귀포시",
  "place": "표선면 가시리 조랑말체험공원 일대",
  "lat": 33.38309593,
  "lng": 126.7362847,
  "months": [4],
  "dates": null,
  "last_held": { "start": "2026-04-04", "end": "2026-04-05" },
  "homepage": "https://www.sgpcanola.com/",
  "summary": "한 줄 소개",
  "highlights": ["유채꽃 광장 야간 개장", "유채 RUN"],
  "tags": ["꽃"],
  "source": "공공데이터",
  "image": {
    "src": "https://upload.wikimedia.org/...jpg",
    "alt": "노란 유채꽃 들판",
    "license": "CC0",
    "page": "https://commons.wikimedia.org/wiki/File:..."
  }
}
```

- `kind`: `festival`(해마다 열리는 축제) · `popup`(한 번만 열리는 팝업) · `exhibition`(전시) · `performance`(공연) · `sport`(스포츠, 축제처럼 해마다 열려 `last_held` 를 씀. 007_sport_kind.sql · seed_sports.sql) · `space`(문화공간: 서점 · 도서관 · 복합문화공간처럼 늘 열려 있는 곳. `dates` · `last_held` 가 모두 `null`, `months` 는 1~12 전부. 008_space_kind.sql · seed_spaces.sql)
- `genre`: 화면의 "분야별로 보기" 아홉 칸. `kind` 는 "기간을 어떻게 읽는지"(해마다 · 한 번), `genre` 는 "무엇을 하러 가는지"입니다. 서버가 `api/services/genre.py` 에서 정합니다.
  - `art`(전시·예술) · `music`(공연·음악) · `film`(영화·영상) · `festival`(축제·행사) · `hobby`(체험·취미) · `space`(문화공간) · `nature`(자연·야외) · `heritage`(전통·역사) · `popup`(팝업)
  - 정하는 순서: 팝업이면 `popup` → 이름 · 장소 · 태그의 낱말(영화제 · 시네마 → `film`, 4.3 · 민속 · 전통 → `heritage`, 만들기 · 공예 · 클래스 → `hobby`, 숲 · 요가 · 걷기 → `nature`, 서점 · 책방 → `space`) → 없으면 `kind` 그대로(전시 → `art`, 공연 → `music`, 축제 → `festival`, 스포츠 → `nature`).
  - 잘못 나뉜 행사는 규칙을 늘리지 않고 `genre.py` 의 `GENRE_CORRECTIONS`(행사 id → genre)에 한 줄 더합니다.
- `months`: 열리는 달(1~12). 서버가 기간에서 계산합니다. 해를 넘기면 `[12, 1]`.
- 문화공간(`space`)은 기간이 없는 장소라 `dates` · `last_held` 가 `null` 이고 `genre` 는 `space` 입니다. 화면은 "상시 운영"으로 보여 주고 끝난 것으로 숨기지 않습니다. `highlights` 는 "쉬는 날 …" · "여는 시간 …" 같은 이용 안내이고, 상세 `info` 는 앞머리를 칸 이름(`쉬는 날` · `여는 시간`)으로 뗍니다. 목록에서는 행사 뒤에 이름 순으로 옵니다.
- 문화공간 데이터는 키 없는 공공데이터(전국도서관표준데이터의 제주 공공 · 장애인도서관, 한국문화정보원 전국 아동서점, 제주놀다 행사 장소의 복합문화공간)에서 `api/tools/space_seed.py` 로 만든 `supabase/seed_spaces.sql` 입니다(008_space_kind.sql 다음에 실행).
- 축제는 `dates` 가 `null`, `last_held` 에 공공데이터에 적힌 올해 개최 기간이 있습니다.
- 팝업 · 전시 · 공연은 `dates` 가 열리는 기간, `last_held` 는 `null` 이고, `tags` 맨 앞에 분야 이름(`"팝업"` · `"전시"` · `"공연"`)이 붙습니다. 끝난 것을 숨기는 것은 화면이 오늘 날짜로 합니다.
- 전시 · 공연은 제주특별자치도 OpenAPI(제주문예회관 · 제주돌문화공원 · 전시문화행사정보 「제주놀다」)에서 `api/tools/culture_seed.py`(+ `nolda_source.py`) 로 만든 `supabase/seed_culture.sql` 입니다. `region` 은 서귀포시도 있습니다. `image` 는 같은 API 가 주는 포스터의 작은 판(https, `license` = `공공데이터`, `page` = 공연장 공식 누리집)이고, 포스터가 없는 행사는 `null` 입니다.
- `indoor`: `true`(실내) · `false`(야외) · `null`(모름). 비 오는 날 실내 추천에 씁니다(006_festival_indoor.sql). 축제는 `false`, 전시 · 공연은 원본의 실내/야외 표시.
- `homepage`, `image` 는 `null` 일 수 있습니다(화면은 사진 대신 픽토그램을 그립니다). `image` 가 있으면 카드에 출처(`page`)와 라이선스를 보여 줍니다.
- `region`: 제주시 · 서귀포시 / `tags`: 팝업 · 전시 · 공연 · 꽃 · 바다 · 먹거리 · 전통문화 · 특산품
- `icon`: 지도 핀 · 카드 그림 이름 (blossom, flower, wheat, sprout, waves, drama, music, landmark, sparkles, fish, citrus, store, palette(전시), theater(공연))

### LocalPlace (특별한 제주: 오일장 · 오름 · 해수욕장 · 올레길 · 향토음식 · 신화와 박물관)

기간이 있는 행사가 아니라 늘 그 자리에 있는 제주다운 곳입니다. 기획: `docs/plan-special-jeju.md`

```json
{
  "id": "market-jeju-city",
  "section": "market",
  "icon": "store",
  "name": "제주시민속오일시장",
  "region": "제주시",
  "address": "제주특별자치도 제주시 오일장서길 26",
  "lat": 33.49724701,
  "lng": 126.4757,
  "summary": "2 · 7일에 서는 제주에서 가장 큰 오일장",
  "tags": ["주차장", "화장실"],
  "info": [{ "label": "장날", "value": "2 · 7일" }],
  "homepage": null,
  "source": "공공데이터",
  "market_days": [2, 7],
  "next_market_day": "2026-12-07",
  "course": null,
  "oreum": null,
  "beach": null,
  "menus": null
}
```

- `section`: `market`(민속오일장) · `oreum`(오름) · `beach`(해수욕장) · `olle`(올레길) · `food`(향토음식) · `myth`(신화와 박물관)
- `icon`: store · mountain · waves · footprints · soup · landmark (칸마다 하나)
- `info`: 상세 표의 줄(`label` · `value`). 칸마다 다릅니다(장날 · 쉬는 날 · 관람료 · 거리 · 주차 …).
- 칸에 해당하지 않는 아래 필드는 `null` 입니다.
  - `market_days` · `next_market_day`(오일장): 장날 끝자리(`[2, 7]` = 2 · 7 · 12 · 17 · 22 · 27일)와 오늘(제주 시간)부터 센 다음 장날. 오늘이 장날이면 오늘 날짜.
  - `course`(올레길): `{ "number": "1", "distance_km": 15.1, "hours": "4~5시간", "start": "시흥초등학교", "end": "광치기해변", "island": false }`
  - `oreum`(오름): `{ "relative_m": 51, "altitude_m": 301.4, "effort": "보통", "parking": null, "toilet": null }` — `effort` 는 가볍게(50m 이하) · 보통(150m 이하) · 땀 좀 나요. 주차장 · 화장실은 서귀포시만 알고 나머지는 `null`(모름).
  - `beach`(해수욕장): `{ "sand_m": 610, "shower": true, "parking": 125, "visitors_last_year": 87087, "crowd": "보통" }` — `crowd` 는 한적해요(5만 명 미만) · 보통 · 붐벼요(15만 명 이상)
  - `menus`(향토음식): `["성게국", "보말국"]`
- 데이터는 키 없는 공공데이터(전국전통시장표준데이터 · 제주 오름 요약설명 · 서귀포시 이용가능 오름 · 해수욕장현황 · 올레코스현황 · 향토음식업소 지정 현황 · 전국박물관미술관정보표준데이터)에서 `api/tools/local_seed.py` 로 만든 `supabase/seed_local.sql` 입니다(009_local_places.sql 다음에 실행). 좌표가 없는 올레 출발점 · 해수욕장 · 신화 장소는 `api/tools/local_tables.py` 에 손으로 적었습니다.

### Itinerary (일정)

```json
[
  {
    "day": 1,
    "date": "2026-12-01",
    "weather": "비",
    "items": [
      { "time": "오전", "spot_id": 12, "title": "아쿠아플라넷 제주", "reason": "비가 와도 즐길 수 있는 실내 코스" }
    ]
  }
]
```

- `time`: 오전 · 점심 · 오후 · 저녁
- `date`, `weather` 는 `null` 일 수 있습니다.

## 목록을 나눠 받기

목록 주소(`/festivals` · `/local` · `/reviews` · `/admin/*`)는 모두 같은 약속으로 나눠 줍니다.

- `GET /주소?size=20` → `{ "items": [...20개], "next_cursor": 20, "total": 57 }`
- `GET /주소?size=20&cursor=20` → 다음 20개, `"next_cursor": 40`
- 마지막 묶음이면 `"next_cursor": null`. `total` 은 조건에 맞는 전체 수입니다.
- **처음 요청에는 `cursor` 를 보내지 않습니다.** 화면은 `next_cursor` 의 뜻을 풀지 않고 받은 값을 그대로 다음 요청의 `cursor` 에 넣습니다.
- 이어지는 요청에도 **같은 검색어 · 필터**를 붙입니다. 검색어 · 필터가 바뀌면 받은 목록과 cursor 를 버리고 처음부터 받습니다.
- `size` 는 1~50(없으면 20). 벗어나면 `422`. `cursor` 가 음수여도 `422`.
- 정렬은 늘 같은 순서입니다(마지막에 `id` 로 한 번 더 줄 세움). 그래서 끝까지 넘기면 겹치거나 빠지는 것이 없습니다.
- 지도 · 칸마다 개수처럼 전체가 한꺼번에 필요한 곳은 `GET /festivals/all` · `GET /local/all` 을 씁니다(나눠 주지 않음).

## 주소 목록

| 방법 | 주소 | 로그인 | 설명 |
|---|---|---|---|
| GET | `/health` | - | `{ "status": "ok" }` |
| GET | `/status` | - | 무엇이 연결됐는지 (운영 확인용) |
| GET | `/meta` | - | 화면에서 쓰는 선택지 |
| GET | `/spots` | - | 관광지 목록 |
| GET | `/spots/{id}` | - | 관광지 한 곳 (없으면 404) |
| GET | `/festivals` | - | 제주 문화생활(축제 · 팝업 · 전시 · 공연) 나눠 받기 · 거르기 (내 주제) |
| GET | `/festivals/all` | - | 문화생활 전체 한꺼번에 (지도 · 칸마다 개수 · 나만의 리스트) |
| GET | `/festivals/{id}` | - | 문화생활 상세: 공식 정보 표 · 데이터 꿀팁 · 장소 안내 (없으면 404) |
| GET | `/festivals/{id}/ai-tips` | - | AI 꿀팁(Gemini, 공식 정보만 근거, 행사마다 한 번 만들어 저장) |
| POST | `/help/ask` | 필요 | 도움말 챗봇 AI 자유 질문(Gemini, 서버의 도움말 지식 파일만 근거). 하루 3번 무료, 그 뒤는 본인 키 |
| GET | `/help/usage` | 필요 | 오늘 남은 무료 AI 질문 수 |
| GET | `/reviews/options` | - | 후기에 고를 수 있는 감정 이모지 · 제주어 태그 목록 |
| GET | `/reviews?kind=festival&place_id=canola` | - | 한 곳의 후기 나눠 받기(최신 순) · 감정 · 태그 모아 센 수 |
| POST | `/reviews` | 필요 | 후기 쓰기 (한 사람이 한 곳에 하나) |
| PATCH | `/reviews/{id}` | 필요 | 내 후기 고치기 (내 글이 아니면 404) |
| DELETE | `/reviews/{id}` | 필요 | 내 후기 지우기 (내 글이 아니면 404) |
| POST | `/reviews/{id}/report` | 필요 | 후기 신고 (서로 다른 3명이 신고하면 숨김) |
| GET | `/admin/whoami` | 관리자 | 관리자인지 확인 (아니면 403) |
| GET · PATCH | `/admin/users` · `/admin/users/{id}` | 관리자 | 사용자 목록 · 이용 정지 / 해제 |
| GET · POST · PATCH | `/admin/festivals` · `/admin/festivals/{id}` | 관리자 | 문화생활 목록 · 추가 · 수정 · 숨김 |
| GET · POST · PATCH | `/admin/local` · `/admin/local/{id}` | 관리자 | 특별한 제주 목록 · 추가 · 수정 · 숨김 |
| GET · PATCH | `/admin/reviews` · `/admin/reviews/{id}` | 관리자 | 후기 목록(신고 많은 순) · 숨김 / 다시 보이기 |
| POST | `/admin/ai/plan` · `/admin/ai/apply` | 관리자 | AI 에 말로 시키기: 바꿀 목록 미리보기 → 고른 것만 적용 |
| GET | `/local` | - | 특별한 제주 나눠 받기. `?section=market&filter=` 로 거르기 |
| GET | `/local/all` | - | 특별한 제주 전체 한꺼번에 (칸마다 개수 · 오늘 서는 장 · 나만의 리스트) |
| GET | `/local/{id}` | - | 특별한 제주 한 곳 (없으면 404) |
| GET | `/weather` | - | 제주시·서귀포시 오늘부터 4일 날씨 |
| POST | `/agent/plan` | - | AI 일정 짜기 |
| GET | `/me` | 필요 | 로그인한 사용자 |
| GET | `/me/favorites` | 필요 | 찜한 관광지 목록 |
| POST | `/me/favorites` | 필요 | 찜 추가 |
| DELETE | `/me/favorites/{spot_id}` | 필요 | 찜 삭제 |
| GET | `/me/trips` | 필요 | 저장한 일정 목록 |
| POST | `/me/trips` | 필요 | 일정 저장 |
| DELETE | `/me/trips/{id}` | 필요 | 일정 삭제 |

### GET /status

배포한 뒤 문제가 생기면 가장 먼저 여는 주소입니다. 키 값은 나오지 않고 "있다/없다"만 나옵니다.

```json
{ "database": "ok", "spots": 68, "ai": "ai", "login": "on", "photos": 55 }
```

- `database`: `ok` 또는 `error`(DB 주소·키가 틀렸거나 테이블이 없음). `error` 면 `spots` 는 `null`.
- `spots`: 관광지 수. `0` 이면 데이터를 아직 넣지 않은 것.
- `ai`: `ai`(AI 키가 있어 AI 로 일정을 짬) 또는 `rule`(키가 없어 규칙으로만 짬).
- `login`: `on` 또는 `off`(Supabase 설정이 비어 있음).
- `photos`: 서버에 들어 있는 사진 수.

### GET /meta

```json
{
  "themes": ["바다", "오름", "숲", "폭포", "박물관", "체험", "카페", "시장", "역사", "아이와", "사진", "드라이브"],
  "areas": ["제주시", "서귀포시", "동부", "서부"],
  "categories": ["관광지", "문화시설", "축제", "레포츠", "쇼핑", "음식점"]
}
```

### GET /spots

쿼리(모두 선택):

| 이름 | 예 | 뜻 |
|---|---|---|
| `q` | `폭포` | 이름·한 줄 소개에서 찾기 |
| `theme` | `바다` | 테마 태그 하나 |
| `area` | `동부` | 지역 |
| `category` | `관광지` | 분류 |
| `indoor` | `true` / `false` | 실내 / 실외 |
| `cursor` | `20` | 다음 묶음의 시작 번호(처음엔 보내지 않음, 받은 `next_cursor` 를 그대로) |
| `size` | `20` | 한 묶음 개수(1~50, 기본 20) |

응답:

```json
{ "items": [ Spot, ... ], "total": 42, "next_cursor": 20 }
```

### GET /festivals

나눠 받기(위 「목록을 나눠 받기」). 서버가 오늘(한국 날짜)로 끝난 팝업 · 먼 스포츠 일정을 빼고 거릅니다.

- 쿼리(모두 선택): `genre`(분야 아홉 칸) · `tag`(꽃 · 바다 · 먹거리 · 특산품 …) · `region`(`제주시` · `서귀포시`) · `q`(이름 · 장소 · 즐길 거리의 일부, 50자까지)
  · `month`(1~12) · `when`(`today` · `weekend` · `2026-12-05`) · `indoor`(`true` 면 실내만) · `status` · `cursor` · `size`. 모르는 값이면 `422`.
- `status`(문화생활 탭의 상태 칩, 오늘 한국 날짜 기준):
  - `now` 진행 중 — 오늘 열리는 것(문화공간은 늘 열려 있어 여기). 정렬: 끝나는 날이 가까운 순(놓치기 쉬운 것부터) → 문화공간은 맨 뒤.
  - `soon` 곧 시작 — 아직 안 열렸고 앞으로 열리는 것(해마다 열리는 축제는 다음 개최). 정렬은 아래 기본 정렬.
  - `past` 지난 — 끝난 지 30일 안 된 팝업 · 전시 · 공연(평소에는 빠지는 것). 정렬: 최근에 끝난 순.
    그보다 오래된 것은 목록에서 빠집니다. 나만의 리스트에 담은 곳은 `/festivals/all` 로 찾으므로 기간과 상관없이 보입니다.
  - 없으면 예전처럼 진행 중 + 곧 시작을 함께 줍니다.
- 기본 정렬: 문화공간(늘 열림)은 맨 뒤 → 이번 달에 가까운 순 → 시작 날짜 → 이름 → id.

```json
{ "items": [ Festival, ... ], "next_cursor": 20, "total": 57, "counts": { "now": 12, "soon": 15, "past": 5 } }
```

- `counts`: 같은 조건(`status` 만 빼고)에서 칩마다 몇 곳인지. 화면은 칩 옆에 숫자로 보여 줍니다.

### GET /festivals/all

쿼리 없음. 숨기지 않은 문화생활 전부(끝난 것 포함)를 한꺼번에 줍니다. 지도 핀 · 칸마다 개수 · 나만의 리스트처럼
화면이 전체로 계산하는 곳만 씁니다. → `{ "items": [ Festival, ... ], "total": 96 }`

### GET /festivals/{id}

`Festival` 의 모든 칸에 세 칸을 더한 `FestivalDetail` 입니다. 없는 id 면 404 `{"detail": "그런 행사가 없어요"}`.

```json
{
  "...Festival 의 칸": "...",
  "info": [ { "label": "기간", "value": "2026년 12.8" }, { "label": "시간", "value": "19:30" }, { "label": "요금", "value": "무료" } ],
  "tips": [ "7일 뒤(12.8)에 시작해요.", "무료로 볼 수 있어요." ],
  "venue": { "name": "제주문예회관", "address": "제주특별자치도 제주시 동광로 69 (일도이동)", "notes": ["버스: ..."], "page": "https://..." }
}
```

- `info`: 공식 정보 표. 축제는 `올해 개최`, 나머지는 `기간`. 전시 · 공연은 `시간` · `요금` 이 붙습니다.
- `tips`: DB 의 사실(기간 · 요금 · 같은 장소에서 기간이 겹치는 행사)로 계산한 꿀팁. 지어낸 문장이나 후기는 없습니다.
- `venue`: 공식 누리집에서 확인한 장소 안내(제주문예회관 · 제주돌문화공원). 없으면 `null`.
- 날짜 계산은 한국 날짜 기준입니다(배포 서버는 세계 표준시).

### GET /festivals/{id}/ai-tips

```json
{ "tips": ["...", "...", "..."], "status": "ok", "model": "gemini-..." }
```

- 공식 정보(`info` · `venue`)만 Gemini 에 주고 "방문 전에 알면 좋은 팁" 최대 3개를 받습니다. **방문 후기가 아닙니다** — 화면은 "AI 참고용"으로 표시합니다.
- `status`: `ok`(새로 만들어 저장) · `cached`(저장해 둔 것, `festival_ai_tips` 표) · `unavailable`(`GEMINI_API_KEY` 가 없거나 AI 가 실패 → `tips` 는 빈 목록).
- AI 는 몇 초 걸려서 상세(`/festivals/{id}`)와 주소를 나눴습니다. 화면은 상세를 먼저 그리고 꿀팁을 뒤이어 채웁니다.

### POST /help/ask

도움말 챗봇에서 사용자가 직접 쓴 질문에 AI 가 답합니다.

```json
요청 { "question": "후기는 어디서 써요?" }
응답 { "answer": "후기 작성 기능은 아직 준비 중이에요. ...", "status": "ok", "free_left": 2 }
```

- **로그인 필요**(`Authorization: Bearer <Supabase 액세스 토큰>`). 없거나 틀리면 `401`. 아무나 서버 키로 AI 를 마구 부르지 못하게 합니다.
- 무료: 서버 키로 **로그인 사용자마다 하루 3번**(한국 날짜, 0시에 다시 3번). 답을 받은 경우(`ok`)만 셉니다. 횟수는 `help_ai_usage` 표(`010_help_ai_usage.sql`).
- 본인 키: 무료를 다 쓴 사용자는 헤더 `X-Gemini-Key: <본인 Gemini 키>` 를 함께 보냅니다. 서버는 그 요청에만 쓰고 **저장 · 기록하지 않으며**, 무료 횟수도 줄지 않습니다. 화면은 키를 그 기기에만 둡니다(웹 브라우저 저장소 · 앱 기기 저장소).
- `question`: 앞뒤 빈칸을 뺀 1 ~ 200자. 비었거나 넘으면 `422`.
- `status`:
  - `ok` — 답이 있음.
  - `limit` — 오늘 무료 3번을 다 썼고 본인 키도 없음(AI 를 부르지 않음). 화면은 본인 키 입력을 안내합니다.
  - `bad_key` — 보낸 본인 키를 Gemini 가 거절함(틀린 키 · 권한 없음). 화면은 키를 다시 넣게 합니다.
  - `unavailable` — 서버 키가 없거나 AI 가 실패(과부하 · 시간 초과 · 이상한 답). 횟수는 줄지 않습니다.
- `free_left`: 이 요청 뒤 오늘 남은 무료 횟수(0 ~ 3).
- 근거는 서버의 `api/data/help_knowledge.md`(탭 설명 · 자주 묻는 질문 · 있는 기능 / 없는 기능) **하나뿐**입니다. 웹 `HELP_TEXT` 를 고치면 이 파일도 함께 고칩니다.
- 없는 기능은 「준비 중이에요」, 지식에 없는 것은 「공식 안내로 확인해 주세요」로 답하게 합니다. 날짜 · 가격 · 주차 같은 사실을 지어내지 않습니다.
- `status`: `ok` · `unavailable`(`GEMINI_API_KEY` 가 없거나 AI 가 실패 → `answer` 는 빈 글자). 화면은 `unavailable` 이면 정해 둔 목차로 안내합니다.
- 질문과 답은 저장하지 않습니다.

### GET /help/usage

로그인 필요. 질문하기 전에 남은 무료 횟수를 보여 줄 때 씁니다.

```json
{ "free_limit": 3, "free_left": 2 }
```

## 후기 (방문 후기 · 감정 · 제주어 태그)

다녀온 사람이 문화생활 · 특별한 제주 한 곳에 짧은 글을 남깁니다. 별점은 없습니다.
글에 **감정 이모지 하나**(고르지 않아도 됨)와 **제주어 태그 여러 개**를 붙입니다. 표는 `reviews` · `review_reports`(`011_reviews.sql`).

### Review

```json
{
  "id": 7,
  "kind": "festival",            // festival(문화생활) · local(특별한 제주)
  "place_id": "canola",          // festivals.id 또는 local_places.id
  "body": "유채꽃이 정말 곱닥했어요",
  "emotion": "love",             // /reviews/options 의 감정 key, 없으면 null
  "tags": ["곱닥하다", "지꺼지다"],
  "author": "ab**",              // 이메일 앞 두 글자 + ** (이메일 전체는 저장 · 공개하지 않음)
  "mine": true,                  // 로그인해서 부른 경우 내 글인지. 로그인 안 했으면 항상 false
  "created_at": "2026-12-07T03:00:00+00:00",
  "edited": false                // 고친 적이 있는지
}
```

### GET /reviews/options

화면이 감정 · 태그 목록을 따로 적지 않도록 서버가 한 곳(`api/constants.py`)에서 줍니다.

```json
{
  "emotions": [ { "key": "love", "emoji": "😍", "label": "좋아요" }, ... ],
  "tags": [ { "word": "지꺼지다", "meaning": "기쁘다, 즐겁다" }, ... ],
  "max_length": 300,
  "max_tags": 5
}
```

- 감정 5개: `love` 😍 좋아요 · `joy` 😊 즐거워요 · `wow` 🤩 놀라워요 · `moved` 🥹 감동이에요 · `calm` 😌 편안해요
- 제주어 태그 10개: 지꺼지다 · 곱닥하다 · 코시롱하다 · 좋아마씨 · 아꼽다 · 하영 좋수다 · 놀멍 쉬멍 · 폭삭 속았수다 · 고맙수다 · 또 오쿠다. 뜻 풀이는 초안이라 확인 뒤 고칩니다.

### GET /reviews

`?kind=festival|local&place_id=...` (둘 다 필요) + `cursor` · `size`(위 「목록을 나눠 받기」). 숨긴 후기는 빼고 최신 순(같으면 id 큰 순). 로그인했으면 내 글이 맨 앞입니다(첫 묶음에서 내 글을 찾을 수 있게).
`total` · `emotions` · `tags` 는 받은 묶음이 아니라 그곳의 후기 전체로 셉니다.
로그인 토큰을 함께 보내면 `mine` 이 채워집니다(토큰이 틀려도 401 이 아니라 로그인 안 한 것으로 봅니다).

```json
{ "items": [ Review, ... ], "next_cursor": null, "total": 3, "emotions": { "love": 2, "joy": 1 }, "tags": { "곱닥하다": 2 } }
```

- 후기가 없으면 `200` 과 빈 목록입니다(오류 아님). 화면은 「아직 후기가 없어요」와 쓰기 칸을 보입니다.
- DB 가 꺼졌거나 표(011)가 없으면 `503` `{ "detail": "후기를 잠시 불러오지 못했어요. …" }`. 쓰기 · 고치기 · 지우기 · 신고도 같습니다. 서버는 다시 시도하지 않고 10초 안에 끊습니다.

### POST /reviews

로그인 필요. `201` 과 만든 `Review`.

```json
요청 { "kind": "festival", "place_id": "canola", "body": "정말 좋았어요", "emotion": "love", "tags": ["지꺼지다"] }
```

- `body`: 앞뒤 빈칸을 뺀 1 ~ 300자. 아니면 `422`.
- `emotion`: 목록의 key 또는 `null`. 목록에 없으면 `422`.
- `tags`: 목록에 없는 말은 버리고, 겹친 것은 하나로, 5개까지 둡니다.
- 없는 곳이면 `404`. 이미 그곳에 후기를 남겼으면 `409`(고치기를 쓰세요).
- 금칙어(욕설)가 있으면 저장하지 않고 `400` `{ "detail": "고운 말로 다시 써 주세요." }`.
- 「다녀온 곳에만 쓰기」는 다녀온 기록이 기기에만 있어 **화면이 막습니다**. 서버는 로그인만 확인합니다.

### PATCH /reviews/{id}

로그인 필요. 요청 `{ "body": "...", "emotion": "joy", "tags": [ ... ] }` (규칙은 POST 와 같음) → `200` `Review`.
내 글이 아니거나 없으면 `404`.

### DELETE /reviews/{id}

로그인 필요. → `204`. 내 글이 아니거나 없으면 `404`.

### POST /reviews/{id}/report

로그인 필요. → `200` `{ "hidden": false }`.
- 같은 사람이 여러 번 신고해도 한 번으로 셉니다. **서로 다른 3명**이 신고하면 숨겨져 목록에 나오지 않습니다(`hidden: true`).
- 내 글은 신고할 수 없습니다(`400`). 없거나 이미 숨긴 후기는 `404`.

### 이용 정지된 사용자

관리자가 정지한 사용자(`profiles.suspended`)는 **후기 쓰기 · 고치기 · 신고**와 **`POST /help/ask`** 에서
`403` `{ "detail": "이용이 정지된 계정이에요. 운영자에게 문의해 주세요." }` 를 받습니다. 보기와 내 후기 지우기는 됩니다.

### GET /local

- 나눠 받기(위 「목록을 나눠 받기」). 쿼리: `section`(선택) — `market` · `oreum` · `beach` · `olle` · `food` · `myth`. 없으면 전부. 모르는 값이면 `422`.
- `filter`(선택): 칸 안의 작은 거르개. 오름 `가볍게` · `보통` · `땀 좀 나요`, 해수욕장 `quiet`(한적한 곳), 올레길 `short`(10km 이하) · `island`(섬 코스),
  향토음식 `갈치` · `고등어` · `국` · `물회` · `고기`, 신화와 박물관 `신화` · `해녀` · `4·3` · `무료`. 그 칸에 없는 값이면 `422`(`section` 없이 보내도 `422`).
- `q`(선택, 50자까지): 이름 · 소개 · 주소의 일부.
- 응답: `{ "items": [LocalPlace, ...], "next_cursor": 20, "total": 9 }` — 칸 순서(위 `section` 순서) → 칸 안 순서 → 이름 → id. 올레길은 코스 번호 순.
  오일장은 다음 장날이 가까운 순(오늘 서는 장이 맨 위) → 이름 → id.
- `GET /local/all` → `{ "items": [LocalPlace, ...], "total": 203 }` 전부 한꺼번에(칸마다 개수 · 오늘 서는 장 · 나만의 리스트).
- 상세 `GET /local/{id}` 는 LocalPlace 하나. 없으면 `404 { "detail": "그런 곳이 없어요" }`

### GET /weather

```json
{
  "rainy_today": true,
  "message": "오늘 제주는 비 소식이 있어요. 실내 코스를 추천해요.",
  "areas": [
    {
      "area": "제주시",
      "days": [
        { "date": "2026-12-01", "label": "비", "icon": "rain", "temp_min": 8.1, "temp_max": 12.4, "rain_prob": 80 }
      ]
    },
    { "area": "서귀포시", "days": [ ... ] }
  ]
}
```

- `icon`: `sun` · `cloud` · `rain` · `snow` · `fog`
- `days` 는 오늘부터 4일. 날씨 서비스(Open-Meteo, 키 없음)가 응답하지 않으면 `503`.
- `rainy_today`: 두 지역 중 한 곳이라도 오늘 비 · 눈이거나 강수 확률 60% 이상. 서버는 같은 답을 30분 동안 기억합니다.

### POST /agent/plan

요청:

```json
{ "message": "부모님과 2박 3일, 많이 걷지 않는 코스", "days": 2, "companions": "부모님", "start_date": "2026-12-01" }
```

- `message` 필수(1~500자). `days` 1~3(기본 2). `companions`, `start_date` 는 선택.

응답:

```json
{
  "mode": "ai",
  "answer": "짧은 설명 글",
  "itinerary": [ ... Itinerary ... ],
  "sources": [ Spot, ... ]
}
```

- `mode`: `ai`(AI 가 짠 일정) 또는 `rule`(AI 를 쓸 수 없을 때 규칙으로 짠 일정). 화면은 `rule` 일 때 "간단 추천" 표시를 붙입니다.
- `sources` 는 일정에 나온 관광지입니다. 일정의 `spot_id` 는 항상 `sources` 안에 있습니다.
- 하루 안의 항목은 오전 → 점심 → 오후 → 저녁 순으로 옵니다.
- 글에서 말한 관광지는 먼저 넣습니다(규칙 방식은 하루 3곳까지). 다 넣지 못하면 `answer` 에 넣지 못한 곳을 적어 줍니다.

### GET /me

```json
{ "id": "사용자 UUID", "email": "user@example.com" }
```

### 찜

- `GET /me/favorites` → `[ Spot, ... ]` (최근에 찜한 순)
- `POST /me/favorites` 요청 `{ "spot_id": 12 }` → `201` `{ "spot_id": 12 }` (이미 찜했어도 201, 없는 관광지면 404)
- `DELETE /me/favorites/12` → `204` (본문 없음)

### 저장한 일정

- `GET /me/trips` → `[ { "id": 3, "title": "부모님과 제주", "itinerary": [ ... ], "created_at": "2026-12-01T03:00:00+00:00" } ]`
- `POST /me/trips` 요청 `{ "title": "부모님과 제주", "itinerary": [ ... ] }` → `201` 저장된 일정
- `DELETE /me/trips/3` → `204` (내 일정이 아니면 404)

## 관리자 주소

웹 `/admin` 이 부릅니다. 고객(운영자)이 개발자 없이 사용자 · 여행지 · 후기를 관리합니다. 표는 `012_admin.sql`.

- **관리자 확인은 서버가 합니다.** 서버 환경변수 `ADMIN_EMAILS`(쉼표로 여러 개)에 적힌 이메일로 로그인한 사람만 통과합니다.
  로그인 안 했으면 `401`, 관리자가 아니면 `403` `{ "detail": "관리자만 쓸 수 있어요." }`. 화면에서 메뉴를 숨기는 것은 편의일 뿐입니다.
- **지우는 주소는 없습니다.** 여행지 · 후기는 숨기고, 사용자는 정지합니다. 모두 되돌릴 수 있습니다(찜 · 일정 · 후기가 가리키고 있어 지우면 깨짐).
- **나눠 받기**: 위 「목록을 나눠 받기」 약속 그대로입니다(`?size=20`, 다음은 `&cursor=` 에 받은 `next_cursor`). 검색어 · `hidden` 도 이어지는 요청에 그대로 붙입니다.
- **검색**: `?q=` 50자까지. 이름(여행지) · 이메일(사용자) · 글(후기)의 일부.
- 값이 틀리면 `422` 와 화면에 그대로 보일 안내 문구 `{ "detail": "이름을 적어 주세요." }`. 없는 것이면 `404`.

### GET /admin/whoami

→ `{ "email": "admin@example.com" }`. 화면이 「관리자 메뉴를 보일지」 정할 때 씁니다.

### 사용자

```json
AdminUser { "id": "UUID", "email": "a@b.com", "suspended": false, "created_at": "2026-12-01T00:00:00+00:00", "review_count": 2 }
```

- `GET /admin/users?q=&cursor=&size=` → `{ "items": [AdminUser], "next_cursor": 20, "total": 31 }` (가입한 순서의 거꾸로)
- `PATCH /admin/users/{id}` 요청 `{ "suspended": true }` → `AdminUser`.
  - **자기 자신은 정지할 수 없습니다**(`400` `{ "detail": "자기 자신은 정지할 수 없어요." }`).
  - 정지하면 후기 쓰기 · 고치기 · 신고, 도움말 AI 질문이 `403` 이 됩니다(위 「이용 정지된 사용자」).
- 사용자 목록은 가입할 때 자동으로 한 줄 적히는 `profiles` 표입니다(로그인 정보 `auth.users` 를 따라 적음).

### 여행지 — 문화생활(`/admin/festivals`) · 특별한 제주(`/admin/local`)

DB 한 줄 모양 그대로 주고받습니다(화면용 계산 값 `months` · `genre` 는 없음). 둘 다 `hidden` 칸이 있습니다.

```json
AdminFestival {
  "id": "admin-3f2a9c1b", "kind": "festival", "icon": "flower", "name": "…", "region": "제주시", "place": "…",
  "lat": 33.5, "lng": 126.5, "start_date": "2026-04-04", "end_date": "2026-04-05",
  "homepage": null, "summary": "", "highlights": [], "tags": [], "indoor": null,
  "source": "직접 입력", "hidden": false, "updated_at": "…"
}
AdminLocalPlace {
  "id": "admin-…", "section": "oreum", "icon": "mountain", "name": "…", "region": "서귀포시", "address": "…",
  "lat": 33.3, "lng": 126.6, "summary": "", "tags": [], "homepage": null, "sort_key": 0,
  "source": "직접 입력", "hidden": false
}
```

- `GET /admin/festivals?q=&hidden=&cursor=&size=` → `{ "items": [AdminFestival], "next_cursor": …, "total": … }`.
  `hidden=true` 숨긴 것만, `false` 보이는 것만, 없으면 전부(숨긴 것도). 이름 순.
- `POST /admin/festivals` → `201` 만든 `AdminFestival`. `id` 는 서버가 `admin-` + 무작위 8글자로 정하고, `source` 는 `직접 입력`.
- `PATCH /admin/festivals/{id}` → **보낸 칸만** 고칩니다. `{ "hidden": true }` 만 보내면 숨김, `false` 면 다시 보이기. 아무 칸도 없으면 `400`.
- `/admin/local` 도 같습니다(`section` 이 `kind` 자리). 특별한 제주의 칸마다 다른 값(`extra`: 장날 · 코스 · 높이 …)은 관리자 화면에서 고치지 않습니다.
- **숨긴 곳**은 `GET /festivals` · `/festivals/{id}` · `/local` · `/local/{id}` 에 나오지 않고(상세는 `404`), 새 후기도 쓸 수 없습니다.

검사 (추가는 필수 칸 모두, 수정은 보낸 칸만):

| 칸 | 규칙 | 안내 문구 |
|---|---|---|
| `name` | 앞뒤 빈칸 뺀 1~100자 | 이름을 적어 주세요. |
| `lat` · `lng` | 위도 33.0~33.7, 경도 126.0~127.0 (제주 안) | 제주 안의 좌표를 넣어 주세요. |
| `region` | 제주시 · 서귀포시 | 지역은 제주시 · 서귀포시 중에서 골라 주세요. |
| `kind` | festival · popup · exhibition · performance · sport · space | 종류를 목록에서 골라 주세요. |
| `section` | market · oreum · beach · olle · food · myth | 칸을 목록에서 골라 주세요. |
| `icon` | 1~30자 | 그림 이름을 적어 주세요. |
| `start_date` · `end_date` | `space` 가 아니면 둘 다 필요, 끝 ≥ 시작 | 시작일과 종료일을 넣어 주세요. / 종료일이 시작일보다 빠를 수 없어요. |
| `homepage` | 비우면 `null`, 있으면 `http(s)://` 로 시작 | 누리집 주소는 http:// 또는 https:// 로 시작해야 해요. |

### 후기 (`/admin/reviews`)

```json
AdminReview {
  "id": 7, "kind": "festival", "place_id": "canola", "place_name": "서귀포 유채꽃축제",
  "body": "…", "emotion": "love", "tags": [], "author": "ab**", "user_email": "abcd@example.com",
  "hidden": true, "report_count": 3, "created_at": "…"
}
```

- `GET /admin/reviews?q=&hidden=&cursor=&size=` → `{ "items": [AdminReview], "next_cursor": …, "total": … }`.
  **신고 많은 순 → 최신 순**이라 신고가 쌓인 후기가 맨 위에 옵니다. `hidden` 은 여행지와 같습니다.
- `PATCH /admin/reviews/{id}` 요청 `{ "hidden": false }` → `AdminReview`.
  - 숨김(`true`): 일반 후기 목록에서 빠집니다.
  - 다시 보이기(`false`): **그 후기의 신고 기록도 지웁니다.** (안 지우면 한 명만 더 신고해도 바로 다시 숨겨지므로)

### AI 에 시키기 (`/admin/ai`)

관리자가 폼 대신 말로 시킵니다(예: 「다음 달 성산 일출축제 추가해 줘」, 「새별오름 숨겨 줘」, 「문화생활 중복 정리해 줘」).
제미나이(`GEMINI_API_KEY`)가 말을 해석하고, **DB 는 바로 바꾸지 않습니다.** 미리보기를 본 관리자가 고른 것만 적용합니다.
대상은 여행지(문화생활 · 특별한 제주)뿐입니다. 사용자 정지 · 후기는 사람이 직접 합니다. 지우기는 없습니다.

#### POST /admin/ai/plan

요청 `{ "command": "새별오름 숨겨 줘" }` (1~500자) → 미리보기. **DB 는 바뀌지 않습니다.**

```json
{
  "status": "ok",
  "summary": "새별오름을 숨길게요.",
  "actions": [
    {
      "op": "hide", "resource": "local", "id": "oreum-1", "name": "새별오름",
      "fields": { "hidden": true }, "before": { "hidden": false },
      "check": [], "error": null, "reason": ""
    }
  ]
}
```

- `status`: `ok` · `empty`(할 일을 찾지 못함 — `actions` 빔) · `unavailable`(키 없음 · AI 실패 · 이상한 답).
- `op`: `add`(추가, `id` 는 null) · `update`(보낸 칸만 고침) · `hide` · `show`.
  「중복 정리」는 서버가 **이름(빈칸 무시)이 같은 보이는 곳**을 찾아, 하나만 남기고 나머지를 `hide` 줄로 만듭니다(AI 가 고르지 않음).
- `resource`: `festivals` · `local`. `fields` 는 관리자 추가 · 수정 주소(위 표)와 같은 칸만 씁니다. 그 밖의 칸은 버립니다.
- `before`: 고칠 칸의 지금 값(`add` 는 null).
- `check`: AI 가 채워 **사람이 확인해야 할 칸**(`lat` · `lng` · `start_date` · `end_date` · `homepage`). 화면이 「확인 필요」로 표시합니다.
- `error`: 검사에 걸린 이유(위 검사 표의 문구, 또는 「그런 곳을 찾지 못했어요.」 · 「이름이 같은 곳이 여러 개예요. 더 정확한 이름을 적어 주세요.」).
  `error` 가 있는 줄은 적용할 수 없습니다.
- 고칠 · 숨길 대상은 **DB 에 실제 있는 곳만**(이름으로 찾음). AI 가 지어낸 `id` 는 쓰지 않습니다.
- 그림(`icon`)이 목록에 없으면 종류 · 칸의 기본 그림으로 바꿉니다. 줄은 한 번에 20개까지.

#### POST /admin/ai/apply

요청 `{ "actions": [ { "op": "hide", "resource": "local", "id": "oreum-1", "fields": { "hidden": true } } ] }` (1~20줄. 미리보기 줄에서 관리자가 고른 것)
→ `{ "results": [ { "ok": true, "op": "hide", "resource": "local", "id": "oreum-1", "name": "새별오름", "error": null } ] }`

- 줄마다 **추가 · 수정 주소와 같은 검사를 다시** 합니다(미리보기 뒤에 값이 바뀌었거나 요청을 손댄 경우). 한 줄이 실패해도 나머지는 적용합니다.
- 추가한 곳의 `source` 는 `AI 입력`, `id` 는 `admin-` + 무작위 8글자.
