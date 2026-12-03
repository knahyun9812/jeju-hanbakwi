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

/** 특별한 제주 탭: 기간이 있는 행사가 아니라 늘 그 자리에 있는 제주다운 곳 */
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

/** 문화생활 탭(분야별 카드 넘겨보기) 문구 */
export const CULTURE_TEXT = {
  title: "문화생활",
  hint: "분야를 고르고 카드를 옆으로 넘겨 보세요. 카드를 누르면 자세히 볼 수 있어요.",
  deckTitle: (label: string) => (label === "문화공간" ? "언제든 들를 수 있는 문화공간" : `곧 열리는 ${label}`),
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
  gone: (n: number) => `끝나서 목록에서 빠진 ${n}곳은 보이지 않아요.`,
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
