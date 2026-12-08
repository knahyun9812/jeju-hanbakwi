// 서비스 이름과 문구를 한 곳에 모았습니다. 브랜드를 바꾸려면 여기만 고치세요.
export const BRAND = {
  // 머리줄 로고 · 브라우저 탭 제목. 영문 이름은 여기 한 곳에만 둡니다(표지는 한글 제목).
  name: "JEJU MOMENT",
  tagline: "제주에서 보내는 특별한 순간",
  // 검색 결과 · 공유 미리보기에 쓰는 한 줄 소개(첫 화면이 곧 문화생활 화면입니다)
  description: "전시 · 공연 · 축제 · 팝업 · 문화공간을 지도에서 한눈에 찾아보세요.",
};

/** 위쪽 메뉴(웹) · 아래 탭(앱) 네 곳. 주소는 웹에서만 씁니다. 나만의 리스트는 맨 오른쪽에 둡니다. */
export const NAV_ITEMS = [
  { href: "/", label: "홈" },
  { href: "/culture", label: "문화생활" },
  { href: "/special", label: "특별한 제주" },
  { href: "/my", label: "나만의 리스트" },
] as const;

/** 머리줄 오른쪽 로그인 · 로그아웃 단추(components/AccountButton.tsx) */
export const ACCOUNT_TEXT = {
  login: "로그인",
  logout: "로그아웃",
  /** 로그인한 사람 이름 자리. 후기 작성자처럼 이메일 앞 두 글자만 보입니다 */
  hello: (name: string) => `${name} 님`,
};

/** 특별한 제주 탭:기간이 있는 행사가 아니라 늘 그 자리에 있는 제주다운 곳 */
export const SPECIAL_TEXT = {
  title: "특별한 제주",
  hint: "오일장 · 오름 · 해수욕장 · 올레길 · 향토음식 · 신화와 박물관. 언제 가도 그 자리에 있는 제주를 모았어요.",
  /** 맨 위 칩 여섯 칸 이름(순서는 lib/api.ts 의 LOCAL_SECTIONS) */
  sections: {
    market: "오일장",
    oreum: "오름",
    beach: "해수욕장",
    olle: "올레길",
    food: "향토음식",
    myth: "신화와 박물관",
  },
  mapHint: "핀을 누르면 이름이 보여요",
  all: "전체",
  count: (n: number) => `${n}곳`,
  empty: "조건에 맞는 곳이 없어요. 거르개를 「전체」로 바꿔 보세요.",
  loading: "특별한 제주를 불러오는 중이에요...",
  loadError: "특별한 제주를 불러오지 못했어요.",
  // 오일장
  marketToday: (names: string[]) => `오늘 열리는 장 ${names.length}곳 · ${names.join(" · ")}`,
  marketNone: "오늘은 열리는 오일장이 없어요. 카드에서 다음 장날을 확인하세요.",
  marketDays: "장날",
  filterLabel: "거르기",
  beachSeason: "지금은 해수욕 철이에요. 해수욕장은 보통 7~8월에 열고, 올해 일정은 제주도 공고로 확인하세요.",
  beachNote: "해수욕장은 보통 7~8월에 열어요. 개장 기간은 해마다 공고로 바뀌어요. 붐빔 정도는 지난해 이용객 수로 나눴어요.",
  olleNote: "지도 핀은 코스 출발점이에요. 추자도 코스(18-1 · 18-2)는 본섬 북쪽 먼 바다라 지도 밖에 있어요.",
  oreumNote: "자연휴식년으로 출입을 막는 오름이 해마다 바뀌어요. 가기 전에 제주도 안내를 확인하세요.",
  marketNote: "날짜 끝자리로 서는 장이에요(2 · 7일장 → 2 · 7 · 12 · 17 · 22 · 27일). 설 · 추석에는 쉬는 장이 있어요.",
  // 상세
  back: (section: string) => `← ${section}`,
  infoHeading: "정보",
  homepage: "공식 안내 보기",
  mapLink: "지도에서 보기",
  notFound: "찾는 곳이 없어요. 주소가 바뀌었을 수 있어요.",
  detailLoading: "정보를 불러오는 중이에요...",
  localHeading: "특별한 제주",
  notice:
    "공공데이터포털(전국전통시장표준데이터 · 제주 오름 요약설명 · 서귀포시 이용가능 오름 · 해수욕장현황 · 올레코스현황 · 향토음식업소 지정 현황 · 전국박물관미술관정보표준데이터)에서 모았어요. 운영 정보는 바뀔 수 있으니 가기 전에 확인하세요.",
};

/** 목록 「더 보기」(나눠 받기) 문구 — 문화생활 · 특별한 제주 · 후기가 함께 씀 */
export const PAGING_TEXT = {
  more: "더 보기",
  loadingMore: "더 불러오는 중...",
  moreError: "다음 목록을 불러오지 못했어요.",
  retry: "다시 시도",
  shown: (shown: number, total: number) => `${total}개 중 ${shown}개를 보고 있어요`,
};

/** 문화생활 탭(분야별 카드 넘겨보기) 문구 */
export const CULTURE_TEXT = {
  title: "문화생활",
  hint: "분야를 고르고 카드를 옆으로 넘겨 보세요. 카드를 누르면 자세히 볼 수 있어요.",
  deckTitle: (label: string) => (label === "문화공간" ? "언제든 들를 수 있는 문화공간" : `곧 열리는 ${label}`),
  /** 상태 칩(진행 중 · 곧 시작 · 지난). 문화공간은 늘 열려 있어 칩을 두지 않습니다. */
  statuses: [
    { status: "now", label: "진행 중" },
    { status: "soon", label: "곧 시작" },
    { status: "past", label: "지난" },
  ] as const,
  statusAria: "기간으로 거르기",
  statusTitle: (status: "now" | "soon" | "past", label: string) =>
    status === "now" ? `지금 볼 수 있는 ${label}` : status === "soon" ? `곧 시작하는 ${label}` : `지난 ${label}`,
  statusNone: (status: "now" | "soon" | "past", label: string) =>
    status === "now"
      ? `지금 진행 중인 「${label}」이 없어요. 「곧 시작」을 눌러 보세요.`
      : status === "soon"
        ? `곧 시작하는 「${label}」이 아직 없어요.`
        : `지난 「${label}」 기록이 없어요.`,
  detail: "자세히 보기",
};

/** 나만의 리스트 탭 · 하트 버튼 문구 */
export const MY_LIST_TEXT = {
  title: "나만의 리스트",
  hint: "하트를 누른 문화생활 · 특별한 제주가 여기에 담겨요. 이 기기(브라우저)에만 저장돼요.",
  count: "담은 곳",
  // 담은 곳만 핀으로 꽂은 지도: 목록만으로는 어디에 있는지 한눈에 알기 어려워서
  mapHeading: "담은 곳 지도",
  mapHint: "내가 하트를 누른 곳만 핀으로 보여요. 핀을 누르면 이름과 기간이 보여요.",
  empty: "아직 담은 곳이 없어요. 카드의 하트를 눌러 담아 보세요.",
  browse: "문화생활 둘러보기",
  add: "나만의 리스트에 담기",
  remove: "나만의 리스트에서 빼기",
  saved: "담았어요",
  // 담은 곳이 목록에 없는 것은 끝나서가 아니라 관리자가 내렸거나 지운 경우(끝난 곳도 리스트엔 그대로 보임)
  gone: (n: number) => `정보가 내려간 ${n}곳은 보이지 않아요.`,
  // 가고 싶은 곳(하트) · 다녀온 곳(날짜와 함께 기록)을 나눠 봅니다.
  wishTab: "가고 싶은 곳",
  visitedTab: "다녀온 곳",
  visitDate: "다녀온 날",
  visit: "다녀왔어요",
  visitedOn: (day: string) => `${day}에 다녀왔어요`,
  undo: "되돌리기",
  visitedEmpty: "아직 다녀온 곳이 없어요. 가고 싶은 곳에서 날짜를 고르고 '다녀왔어요'를 눌러 보세요.",
  visitedMapHeading: "다녀온 곳 지도",
  visitedMapHint: "다녀왔어요를 누른 곳만 핀으로 보여요.",
  // 갈 날: 가고 싶은 곳마다 언제 갈지 하나 정해 두면 내 캘린더에 찍혀요.
  planDate: "갈 날",
  planClear: "갈 날 지우기",
  // 목록 / 캘린더 전환과 내 캘린더
  viewLabel: "보는 방식",
  viewList: "목록",
  viewCalendar: "캘린더",
  calendarHeading: "내 캘린더",
  calendarHint: "가고 싶은 곳의 행사 기간 · 갈 날 · 다녀온 날을 한 달에 모아 봐요. 날짜를 누르면 그날의 곳이 보여요.",
  monthTitle: (month: string) => `${month.slice(0, 4)}년 ${Number(month.slice(5, 7))}월`,
  prevMonth: "이전 달",
  nextMonth: "다음 달",
  thisMonth: "이번 달",
  dayTypes: { period: "행사 기간", plan: "갈 날", visit: "다녀온 날" },
  dayEmpty: "이날은 찍힌 곳이 없어요.",
  pickDay: "날짜를 누르면 그날의 곳이 여기에 보여요.",
};

// 제주 문화생활(전시 · 팝업 · 축제 · 공연) 화면 문구
export const FESTIVAL_TEXT = {
  // 표지: 큰 한글 제목(줄마다 끊어 둠) + 한 줄 소개. 잡지 표지처럼 짧게 둡니다.
  coverLines: ["제주에서 보내는", "특별한 순간"],
  // 문화생활은 늘 일상에 있다는 뜻으로, 도민의 일상과 여행자의 여행을 함께 담았습니다(줄마다 끊어 둠).
  descriptionLines: ["매일의 일상에도, 한 번의 여행에도.", "제주에서의 문화생활을 가까이 만나 보세요."],
  /** 목록 제목: 분류("전시" 등)와 달을 고르면 그에 맞게 */
  listTitle: (category: string | null, month: number | null, when: string | null = null) => {
    const what = category ?? "문화생활";
    if (when) return `${when}에 열리는 ${what}`;
    if (month) return `${month}월에 열리는 ${what}`;
    // 문화공간(서점 · 도서관)은 "곧 열리는" 것이 아니라 늘 운영하는 곳이라 따로 씁니다
    return what === "문화공간" ? "언제든 들를 수 있는 문화공간" : `곧 열리는 ${what}부터`;
  },
  empty: "조건에 맞는 행사가 없어요. 조건을 줄여 보세요.",
  mapHeading: "제주 문화생활 지도",
  mapHint: "핀을 누르면 이름과 기간이 보여요",
  /** 핀 크기 · 흐림 설명(색은 분야라서 시기는 크기로 알려 줌) */
  mapSizeHint: "큰 핀 = 이번 달 · 흐린 핀 = 두 달 뒤부터",
  mapNotice:
    "축제 핀은 공공데이터의 개최지 좌표, 전시 · 공연은 공연장 · 미술관마다 핀 하나, 팝업 핀은 화면 확인용 샘플 위치입니다. 끝난 행사는 지도에서 빠집니다. 핀 색은 분야, 크기는 시기예요. 문화공간(서점 · 도서관 …)은 늘 열려 있어 갈색 핀으로 보여요. 크게 확대하면 동 경계와 이름이 보여요.",
  // 경계 자료는 CC BY 4.0 이라 출처를 꼭 적어야 합니다(web/scripts/jeju_regions.py).
  mapSource: "읍면동 경계: 통계청 SGIS(공공누리 제1유형) · 가공 vuski/admdongkor(CC BY 4.0)",
  mapSourceUrl: "https://github.com/vuski/admdongkor",
  kindHeading: "분야별로 보기",
  /** 3 × 3 옆 「특별한 제주」 탭으로 가는 칸(주황 바탕 · 귤) */
  specialTile: "특별한 제주",
  specialTileHint: "오름 · 해변 · 올레길",
  specialTileAria: "특별한 제주 탭으로 가기",
  /** 그 분야에 모은 행사가 아직 하나도 없을 때(문화공간 등) */
  genreNone: (label: string) => `아직 모아 둔 「${label}」 소식이 없어요. 새 소식이 생기면 여기에 채워 둘게요.`,
  loading: "문화생활 정보를 불러오는 중이에요...",
  loadError: "문화생활 정보를 불러오지 못했어요.",
  loadErrorHint: "서버(api)가 켜져 있는지 확인한 뒤 다시 불러와 주세요.",
  /** 홈 3 × 3 아래 버튼: 고른 분야가 있으면 그 분야 카드로 */
  deckLink: (label: string | null) => (label ? `「${label}」 카드 넘겨보기` : "문화생활 카드 넘겨보기"),
  notice:
    "축제는 공공데이터포털 전국문화축제표준데이터(2026년 개최 기록), 전시 · 공연은 제주특별자치도 OpenAPI(제주문화예술진흥원 · 제주돌문화공원 · 전시문화행사정보)에서 가져왔습니다. 팝업은 공공데이터에 없어 이름에 「(샘플)」이 붙은 지어낸 자료입니다. 일정은 바뀔 수 있으니 가기 전에 공식 안내를 확인하세요.",
};

// 문화생활 상세 화면 문구
export const DETAIL_TEXT = {
  back: "← 처음 화면으로",
  /** "← 전시·예술 카드": 문화생활 탭의 그 분야 카드 묶음으로 */
  backToDeck: "카드",
  infoHeading: "공식 정보",
  officialLink: "공식 안내 보기",
  tipsHeading: "알아 두면 좋은 꿀팁",
  tipsNote: "공식 데이터(기간 · 요금 · 같은 장소의 다른 행사)로 정리했어요.",
  aiHeading: "AI 꿀팁",
  aiNote: "AI가 위 공식 정보만 보고 만든 참고용 팁이에요. 방문 후기가 아니니 중요한 내용은 공식 안내로 확인하세요.",
  aiLoading: "AI가 꿀팁을 정리하는 중이에요...",
  aiUnavailable: "AI 꿀팁을 아직 준비하지 못했어요. 잠시 뒤 다시 열어 보세요.",
  venueHeading: "장소 안내",
  venueNote: "공식 누리집에서 확인한 내용이에요.",
  mapLink: "지도에서 보기",
  notFound: "찾는 행사가 없어요. 이미 끝나서 지워졌을 수 있어요.",
  loading: "행사 정보를 불러오는 중이에요...",
};

// 방문 후기 칸(문화생활 · 특별한 제주 상세 아래) 문구. 감정 · 태그 이름은 서버(GET /reviews/options)가 줍니다.
export const REVIEW_TEXT = {
  heading: "방문 후기",
  note: "다녀온 사람이 남긴 짧은 글이에요. 별점 대신 그때의 기분과 제주어 한마디를 붙여요.",
  loading: "후기를 불러오는 중이에요...",
  loadError: "후기를 잠시 불러오지 못했어요. 잠시 뒤 다시 시도해 주세요.",
  retry: "다시 시도",
  empty: "아직 후기가 없어요. 첫 후기를 남겨 보세요.",
  count: (n: number) => `${n}개`,
  // 쓰기 자리
  loginOff: "로그인 설정이 없어 후기를 쓸 수 없어요. 읽기는 누구나 할 수 있어요.",
  checking: "로그인 확인 중이에요...",
  login: "구글로 로그인",
  loginWhy: "후기는 로그인한 뒤, 「다녀왔어요」로 기록한 곳에만 쓸 수 있어요.",
  needLogin: "로그인해야 후기를 남길 수 있어요. 쓰던 글은 그대로 둘게요.",
  notVisited: "「다녀왔어요」로 기록한 곳에만 후기를 쓸 수 있어요. 나만의 리스트에서 다녀온 날을 기록해 주세요.",
  myListLink: "나만의 리스트로 가기",
  writeTitle: "후기 쓰기",
  editTitle: "내 후기 고치기",
  placeholder: "어땠는지 짧게 남겨 주세요",
  emotionLabel: "그때 기분(하나만, 안 골라도 돼요)",
  tagLabel: (max: number) => `제주어 한마디(${max}개까지)`,
  submit: "올리기",
  update: "고치기",
  edit: "고치기",
  cancel: "취소",
  remove: "지우기",
  removeConfirm: "내 후기를 지울까요? 되돌릴 수 없어요.",
  report: "신고",
  reportConfirm: "이 후기를 신고할까요? 여러 사람이 신고하면 숨겨져요.",
  mine: "내 후기",
  edited: "고침",
  tooLong: (max: number) => `${max}자까지 쓸 수 있어요.`,
  ok: {
    saved: "후기를 올렸어요.",
    updated: "후기를 고쳤어요.",
    deleted: "후기를 지웠어요.",
    reported: "신고했어요. 고마워요.",
    hidden: "신고가 모여 이 후기를 숨겼어요.",
  },
  errors: {
    relogin: "로그인이 풀렸어요. 다시 로그인해 주세요.",
    badWord: "고운 말로 다시 써 주세요.",
    ownReport: "내 후기는 신고할 수 없어요.",
    duplicate: "이곳에는 이미 후기를 남겼어요. 내 후기를 고쳐 주세요.",
    invalid: "글이 너무 길거나 비어 있어요.",
    gone: "이미 지워졌거나 숨겨진 후기예요.",
    offline: "서버에 닿지 못했어요. 잠시 뒤 다시 해 주세요.",
  },
  // 나만의 리스트 「다녀온 곳」 카드 버튼
  writeButton: "후기 쓰기",
};

// 언제 갈까 · 날씨 문구
export const WHEN_TEXT = {
  label: "언제 갈까요",
  any: "언제든",
  today: "오늘",
  weekend: "이번 주말",
  pickDate: "날짜 고르기",
  indoorOnly: "실내만 보기",
  festivalNote: "축제는 공공데이터의 올해 개최 기간으로 예상한 날짜예요.",
  rain: (day: string, area: string, prob: number) => `${day} ${area}에 비 소식이 있어요(강수 확률 ${prob}%). 실내 전시 · 공연은 어때요?`,
  rainButton: "실내만 보기",
};

/** 홈 지도 "내 위치" 문구(lib/myLocation.ts · components/FestivalMap.tsx) */
export const LOCATION_TEXT = {
  near: "내 위치 주변을 보여 드려요",
  outside: "지금은 제주 밖에 계셔서 제주 전체를 보여 드려요",
  denied: "위치 권한이 없어 제주 전체를 보여 드려요",
  unavailable: "위치를 찾지 못해 제주 전체를 보여 드려요",
  meButton: "내 위치",
  allButton: "제주 전체",
  meMarker: "내 위치",
} as const;

/**
 * 도움말 챗봇(모든 화면 오른쪽 아래 떠 있는 버튼) 목차 · 정해 둔 답.
 * 없는 기능을 있는 것처럼 안내하지 않으려고 답마다 status 를 붙입니다.
 * ready = 지금 있어요 · partial = 일부만 있어요 · soon = 준비 중이에요.
 * 자유 질문(AI)은 api/ 서버의 POST /help/ask 를 거칩니다(AGENTS.md: 화면에서 Gemini 를 직접 부르지 않음).
 */
export const HELP_TEXT = {
  open: "도움말 챗봇 열기",
  close: "도움말 닫기",
  title: "제주 모먼트 도우미",
  greeting: "안녕하세요! 궁금한 곳을 골라 주세요. 탭 설명과 자주 묻는 질문을 정리해 두었어요.",
  again: "다른 것도 궁금하면 골라 주세요.",
  backToTopics: "처음 목차로",
  go: "바로 가기",
  // 패널 아래 「AI 자유 질문」. 서버 POST /help/ask 의 status 마다 문구를 둡니다(docs/api.md).
  ai: {
    placeholder: "목차에 없는 것을 직접 물어보세요 (200자까지)",
    send: "보내기",
    sending: "AI 가 답을 찾는 중이에요…",
    label: "AI 답변 · 참고용",
    login: "구글로 로그인하고 AI 에게 묻기",
    loginWhy: "AI 질문은 구글 로그인한 분께 하루 3번 무료예요. 나만의 리스트는 로그인 없이 그대로 써요.",
    loginOff: "로그인 설정이 아직 없어요. web/.env.local 에 Supabase 주소와 공개 키를 넣으면 쓸 수 있어요.",
    checking: "로그인 확인 중…",
    logout: "로그아웃",
    freeLeft: (n: number) => `오늘 무료 ${n}번 남음`,
    ownKeyInUse: "내 Gemini 키로 묻는 중",
    tooLong: "200자까지 쓸 수 있어요.",
    limit: "오늘 무료 3번을 다 썼어요. 내일 0시에 다시 3번 생겨요. 지금 더 물으려면 내 Gemini 키를 넣어 주세요.",
    badKey: "넣은 Gemini 키가 맞지 않아요. 키를 확인해서 다시 넣어 주세요.",
    unavailable: "지금은 AI 가 답하기 어려워요. 목차에서 골라 주세요.",
    relogin: "로그인이 풀렸어요. 다시 로그인해 주세요.",
    offline: "서버에 닿지 않아요. 잠시 뒤 다시 보내거나 목차에서 골라 주세요.",
    keyTitle: "내 Gemini 키 넣기",
    keyHow: "Google AI Studio(aistudio.google.com)의 「Get API key」에서 무료로 받을 수 있어요.",
    keyGet: "키 받으러 가기",
    keyGetUrl: "https://aistudio.google.com/apikey",
    keyNote: "키는 이 브라우저에만 저장돼요. 서버는 그 질문에만 쓰고 저장하지 않아요.",
    keyPlaceholder: "AIza 로 시작하는 키",
    keySave: "저장",
    keyClear: "키 지우기",
  },
  status: { ready: "지금 있어요", partial: "일부만 있어요", soon: "준비 중이에요" },
  topics: [
    {
      id: "home",
      title: "홈",
      summary:
        "제주 문화생활 추천 및 주요 소식 안내. 표지 아래 오늘 날씨 → 어디로 · 무엇을 · 언제 → 지도 → 분야 아홉 칸 순서예요. 조건을 고르면 지도에 맞는 곳만 핀으로 보여요.",
      link: { href: "/", label: "홈" },
      questions: [
        {
          q: "오늘 · 이번 주말에 갈 만한 곳은요?",
          a: "홈의 「언제 갈까요」에서 오늘 · 이번 주말 · 날짜 고르기를 누르면 그때 열리는 곳만 지도에 남아요. 그날 비 소식이 있으면 「실내만 보기」를 권해 드려요.",
          status: "ready",
        },
        {
          q: "지역별로 볼 수 있나요?",
          a: "홈의 「어디로」에서 제주시 · 서귀포시를 고를 수 있어요. 지도를 확대하면 읍 · 면 · 동 경계와 이름도 보여요.",
          status: "ready",
        },
        {
          q: "계절별 추천이 있나요?",
          a: "달을 고르면 그 달에 열리는 문화생활만 볼 수 있어요. 계절로 묶어 추천하는 기능은 아직 준비 중이에요.",
          status: "partial",
        },
        {
          q: "인기 · 신규 추천이 있나요?",
          a: "아직 없어요. 조회수나 등록일 자료를 모으지 않아서, 지금은 곧 열리는 순서로 보여 드려요.",
          status: "soon",
        },
      ],
    },
    {
      id: "culture",
      title: "문화생활",
      summary:
        "문화생활 검색 및 참여 정보 안내. 위 분야 줄에서 아홉 분야 중 하나를 고르고, 큰 카드를 옆으로 넘겨 보세요. 카드를 누르면 공식 정보 · 꿀팁 · 장소 안내가 나와요.",
      link: { href: "/culture", label: "문화생활" },
      questions: [
        {
          q: "이번 달 새로 등록된 문화생활은요?",
          a: "아직 등록한 날짜를 모으지 않아 「새로 등록된 것」만 따로 볼 수는 없어요. 준비 중이에요.",
          status: "soon",
        },
        {
          q: "마감 임박한 문화생활만 볼 수 있나요?",
          a: "마감 임박만 모아 보는 기능은 준비 중이에요. 지금은 카드와 상세에서 기간을 확인해 주세요.",
          status: "soon",
        },
        {
          q: "참여 정보가 바뀐 곳을 알 수 있나요?",
          a: "바뀐 내용을 알려 주는 기능은 아직 없어요. 일정은 바뀔 수 있으니 상세의 「공식 안내 보기」로 확인해 주세요.",
          status: "soon",
        },
      ],
    },
    {
      id: "special",
      title: "특별한 제주",
      summary:
        "제주만의 지역 문화와 숨은 콘텐츠 소개. 오일장 · 오름 · 해수욕장 · 올레길 · 향토음식 · 신화와 박물관처럼 언제 가도 그 자리에 있는 제주를 모았어요.",
      link: { href: "/special", label: "특별한 제주" },
      questions: [
        {
          q: "이 문화생활에 얽힌 제주 이야기가 있나요?",
          a: "행사마다 제주 이야기를 붙이는 기능은 준비 중이에요. 제주 신화가 궁금하면 「신화와 박물관」 칸을 둘러보세요.",
          status: "soon",
        },
        {
          q: "숨은 명소와 지역 문화를 보고 싶어요",
          a: "특별한 제주 탭의 여섯 칸에서 볼 수 있어요. 오일장은 오늘 열리는 장을 알려 주고, 지도 핀을 누르면 이름이 보여요.",
          status: "ready",
        },
        {
          q: "소상공인 · 지역 작가 콘텐츠도 있나요?",
          a: "아직 없어요. 지금은 제주도가 지정한 향토음식점을 「향토음식」 칸에서 볼 수 있어요.",
          status: "soon",
        },
      ],
    },
    {
      id: "my",
      title: "나만의 리스트",
      summary:
        "관심 콘텐츠 저장 방법과 개인 취향 관리. 로그인 없이 이 기기(브라우저)에만 저장돼요. 다른 기기와는 리스트가 따로예요.",
      link: { href: "/my", label: "나만의 리스트" },
      questions: [
        {
          q: "가고 싶은 곳 · 다녀온 곳은 어떻게 나눠요?",
          a: "카드의 하트를 누르면 「가고 싶은 곳」에 담겨요. 카드 아래에서 다녀온 날을 고르고 「다녀왔어요」를 누르면 「다녀온 곳」으로 옮겨지고, 「되돌리기」로 다시 돌릴 수 있어요.",
          status: "ready",
        },
        {
          q: "후기는 어떻게 써요?",
          a: "「다녀왔어요」로 기록한 곳의 상세 화면 맨 아래 「방문 후기」에서 구글로 로그인한 뒤 써요. 나만의 리스트 「다녀온 곳」 카드의 「후기 쓰기」를 누르면 바로 가요. 별점 대신 감정 하나와 제주어 태그를 붙일 수 있고, 내 글은 고치거나 지울 수 있어요. 읽기는 누구나 할 수 있어요.",
          status: "ready",
        },
        {
          q: "캘린더 꿀팁이 있나요?",
          a: "가고 싶은 곳 카드 아래에서 「갈 날」을 고르면 캘린더에 점이 찍혀요. 제목 옆 「캘린더」를 누르면 행사 기간 띠 · 갈 날 · 다녀온 날을 한 달에 모아 보고, 날짜를 누르면 그날의 곳이 보여요.",
          status: "ready",
        },
      ],
    },
    {
      id: "faq",
      title: "자주 묻는 질문",
      summary: "주차 · 편의시설 · 제주 교통 · 관광지 순환버스에 대해 지금 알려 드릴 수 있는 것을 모았어요.",
      link: null,
      questions: [
        {
          q: "주차할 곳이 있나요?",
          a: "일부만 있어요. 오일장 · 오름 카드에 주차장 표시가, 해수욕장 상세에 주차 대수가 있고, 제주문예회관 · 제주돌문화공원 행사는 상세의 「장소 안내」에서 볼 수 있어요. 다른 곳은 공식 안내로 확인해 주세요.",
          status: "partial",
        },
        {
          q: "화장실 같은 편의시설은요?",
          a: "오일장 · 오름 카드에 화장실, 해수욕장 카드에 샤워장 표시가 있어요. 다른 곳의 편의시설 정보는 아직 모으지 못했어요.",
          status: "partial",
        },
        {
          q: "제주에서 버스로 갈 수 있나요?",
          a: "제주문예회관 · 제주돌문화공원 행사 상세에만 버스 노선 안내가 있어요. 다른 곳의 교통 안내는 준비 중이에요.",
          status: "partial",
        },
        {
          q: "관광지 순환버스 정보가 있나요?",
          a: "아직 순환버스 자료가 없어요. 준비 중이에요.",
          status: "soon",
        },
      ],
    },
  ],
} as const;

/**
 * 개인정보 처리방침 · 수집 · 이용 동의 문구(웹 /privacy 화면 · 로그인 전 동의 창).
 * 학습용 초안입니다 — 법률 검토를 받은 문서가 아닙니다. 앱 brand.dart 의 PrivacyText 와 같은 글을 둡니다.
 * 수집 항목을 바꾸면(예: 서버에 새 개인정보 저장) 이 글과 lib/consent.ts 의 CONSENT_VERSION 을 함께 올립니다.
 */
export const PRIVACY_TEXT = {
  title: "개인정보 처리방침",
  draftNote: "학습용 초안입니다. 법률 검토를 받은 문서가 아니며 실제 서비스에는 그대로 쓰지 마세요.",
  effective: "시행일 2026년 12월 7일",
  intro:
    "JEJU MOMENT 는 구글 로그인을 한 분께만 개인정보를 받습니다. 로그인하지 않으면 개인정보를 받지 않으며, 나만의 리스트(가고 싶은 곳 · 다녀온 곳 · 갈 날)는 이 기기에만 저장돼 서버로 보내지 않습니다.",
  sections: [
    {
      h: "1. 받는 항목",
      items: [
        "구글 계정 정보: 이메일, 이름, 프로필 사진 주소, 구글 계정 고유번호",
        "이용 기록: 도움말 AI 를 날짜별로 몇 번 썼는지(질문 내용은 저장하지 않음)",
        "방문 후기: 직접 쓴 글 · 고른 감정 · 제주어 태그 · 쓴 시각, 신고 기록(누가 어떤 후기를 신고했는지)",
      ],
    },
    {
      h: "2. 쓰는 목적",
      items: [
        "로그인한 사람이 맞는지 확인",
        "도움말 AI 하루 무료 횟수(3번) 세기",
        "방문 후기를 보여 주기(작성자는 이메일 앞 두 글자 + ** 로만 공개), 내 글만 고치거나 지우게 하기, 같은 사람의 겹친 신고 막기",
      ],
    },
    {
      h: "3. 보관 기간",
      items: [
        "회원 탈퇴(계정 삭제)를 요청할 때까지. 계정을 지우면 이용 기록 · 후기 · 신고 기록도 함께 지웁니다.",
        "후기는 직접 지우면 바로 지웁니다. 서로 다른 3명이 신고한 후기는 목록에서 숨깁니다.",
      ],
    },
    {
      h: "4. 맡기는 곳(처리 위탁 · 국외 이전)",
      items: [
        "Supabase — 로그인 계정과 DB 보관(해외 서버)",
        "Google — 구글 로그인, Gemini(AI 질문을 보내 답을 받음, 해외 서버)",
        "Vercel — 웹 · 서버 실행(해외 서버)",
      ],
    },
    {
      h: "5. 저장하지 않는 것",
      items: [
        "AI 에게 보낸 질문과 답",
        "직접 넣은 본인 Gemini 키 — 이 기기에만 두고, 질문할 때만 서버를 거쳐 Google 로 보냅니다",
      ],
    },
    {
      h: "6. 내 권리",
      items: [
        "동의하지 않아도 됩니다. 그러면 AI 질문과 후기 쓰기 · 신고만 쓸 수 없고, 후기 읽기를 포함한 나머지 기능은 그대로 씁니다.",
        "언제든 로그아웃할 수 있고, 아래 연락처로 열람 · 삭제(탈퇴)를 요청할 수 있습니다.",
      ],
    },
    {
      h: "7. 문의",
      items: ["개인정보 담당: (연락처를 적어 주세요)"],
    },
  ],
  back: "← 처음으로",
  /** 로그인 전 동의 창 */
  consent: {
    title: "개인정보 수집 · 이용 동의",
    rows: [
      ["받는 항목", "이메일, 이름, 프로필 사진, 구글 계정 고유번호, AI 사용 횟수, 직접 쓴 후기 · 신고 기록"],
      ["쓰는 목적", "로그인 확인, AI 질문 하루 무료 횟수 세기, 후기 보여 주기(작성자는 이메일 앞 두 글자만 공개)"],
      ["보관 기간", "회원 탈퇴(계정 삭제)까지"],
    ],
    refuse: "동의하지 않아도 돼요. 그러면 AI 질문과 후기 쓰기만 쓸 수 없어요.",
    check: "(필수) 위 내용에 동의합니다",
    policyLink: "개인정보 처리방침 전문 보기",
    cancel: "취소",
    agree: "동의하고 구글로 로그인",
  },
  footer: "개인정보 처리방침",
} as const;

/** 관리자 화면 /admin (고객 · 운영자용). 검사 문구는 서버(api/services/admin.py)와 같게 둡니다. */
export const ADMIN_TEXT = {
  title: "관리자",
  checking: "관리자인지 확인하는 중이에요…",
  needLogin: "관리자 화면은 로그인해야 볼 수 있어요.",
  noLoginSetup: "로그인 설정이 아직 없어요. 운영 서버에서 열어 주세요.",
  login: "구글로 로그인",
  forbidden: "관리자만 볼 수 있는 화면이에요. 관리자 이메일 등록은 서버 담당자에게 요청해 주세요.",
  serverDown: "서버에 닿지 못했어요. 잠시 뒤 다시 시도해 주세요.",
  sessionExpired: "로그인이 풀렸어요. 다시 로그인해 주세요.",
  retry: "다시 시도",
  tabs: { users: "사용자", festivals: "문화생활", local: "특별한 제주", reviews: "후기", ai: "AI 에게 시키기" },
  ai: {
    intro: "여행지(문화생활 · 특별한 제주)를 말로 시키면 AI 가 바꿀 목록을 먼저 보여 줘요. 고른 줄만 적용돼요.",
    placeholder: "예: 내년 1월 1일 성산일출봉 해맞이 축제 추가해 줘 / 새별오름 숨겨 줘 / 문화생활 중복 정리해 줘",
    examples: ["새별오름 숨겨 줘", "문화생활 중복 정리해 줘", "올레 1코스 소개를 더 짧게 고쳐 줘"],
    ask: "AI 에게 시키기",
    asking: "AI 가 생각하는 중이에요…",
    notReady: "AI 를 지금 쓸 수 없어요.",
    empty: "할 일을 찾지 못했어요. 여행지 이름과 할 일을 더 분명히 적어 주세요.",
    previewTitle: "바꿀 목록 (아직 적용 전)",
    checkBadge: "확인 필요",
    checkHint: "「확인 필요」 칸은 AI 가 채운 값이에요. 지도 · 공식 안내로 맞는지 보고 적용하세요.",
    apply: (n: number) => `고른 ${n}줄 적용`,
    applying: "적용하는 중…",
    cancel: "취소",
    nothingSelected: "적용할 줄을 골라 주세요.",
    resultTitle: "적용 결과",
    resultOk: "적용했어요",
    again: "새로 시키기",
    ops: { add: "추가", update: "고치기", hide: "숨기기", show: "다시 보이기" },
    resources: { festivals: "문화생활", local: "특별한 제주" },
    hiddenLabel: "보이기",
    hiddenValue: (hidden: unknown) => (hidden ? "숨김" : "보임"),
    emptyValue: "(없음)",
  },
  searchPlaceholder: { users: "이메일 일부", festivals: "이름 일부", local: "이름 일부", reviews: "후기 글 일부" },
  search: "찾기",
  hiddenFilter: { "": "전체", false: "보이는 것", true: "숨긴 것" },
  loading: "불러오는 중이에요…",
  empty: "조건에 맞는 것이 없어요.",
  emptyHint: "검색어나 보기 조건을 바꿔 보세요.",
  more: "더 보기",
  moreLoading: "불러오는 중…",
  total: (shown: number, total: number) => `${total}개 중 ${shown}개`,
  hiddenBadge: "숨김",
  suspendedBadge: "정지",
  meBadge: "나",
  hide: "숨기기",
  unhide: "다시 보이기",
  suspend: "이용 정지",
  release: "정지 풀기",
  edit: "고치기",
  add: "새로 등록",
  confirmHide: (name: string) => `「${name}」을(를) 숨길까요? 일반 화면에서 안 보이고, 언제든 다시 보이게 할 수 있어요.`,
  confirmSuspend: (email: string) => `${email} 님을 이용 정지할까요? 후기 쓰기 · 신고 · AI 질문을 못 하게 돼요. 언제든 풀 수 있어요.`,
  reviewCount: (n: number) => `후기 ${n}`,
  reportCount: (n: number) => `신고 ${n}`,
  reviewHint: "신고가 많은 후기부터 보여요. 다시 보이게 하면 그 후기의 신고 기록도 지워져요.",
  joined: "가입",
  form: {
    addTitle: "새로 등록",
    editTitle: "고치기",
    save: "저장",
    saving: "저장하는 중…",
    cancel: "닫기",
    saved: "저장했어요.",
    required: "* 꼭 넣을 칸",
    kind: "종류",
    section: "칸",
    icon: "그림",
    name: "이름",
    region: "지역",
    place: "장소",
    address: "주소",
    lat: "위도 (33.0 ~ 33.7)",
    lng: "경도 (126.0 ~ 127.0)",
    startDate: "시작일",
    endDate: "종료일",
    homepage: "누리집 주소",
    summary: "소개",
    highlights: "즐길 거리 (쉼표로 나눔)",
    tags: "태그 (쉼표로 나눔)",
    indoor: "실내 / 야외",
    indoorOptions: { "": "모름", true: "실내", false: "야외" },
    noDatesHint: "문화공간은 기간 없이 비워 둬도 돼요.",
  },
  errors: {
    name: "이름을 적어 주세요.",
    coords: "제주 안의 좌표를 넣어 주세요.",
    region: "지역은 제주시 · 서귀포시 중에서 골라 주세요.",
    kind: "종류를 목록에서 골라 주세요.",
    section: "칸을 목록에서 골라 주세요.",
    icon: "그림 이름을 적어 주세요.",
    dates: "시작일과 종료일을 넣어 주세요.",
    dateOrder: "종료일이 시작일보다 빠를 수 없어요.",
    homepage: "누리집 주소는 http:// 또는 https:// 로 시작해야 해요.",
    nothingChanged: "고친 칸이 없어요.",
  },
};
