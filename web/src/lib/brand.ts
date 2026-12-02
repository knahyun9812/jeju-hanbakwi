// 서비스 이름과 문구를 한 곳에 모았습니다. 브랜드를 바꾸려면 여기만 고치세요.
export const BRAND = {
  name: "제주 한 바퀴",
  tagline: "나만의 제주 여행 길잡이",
  // 내 주제(제주 문화생활: 전시 · 팝업 · 축제 · 공연)가 첫 화면 제목에 바로 보이게 합니다.
  // 아래 검색창은 관광지 검색이라 소개에 함께 적습니다.
  description:
    "전시 · 팝업 · 축제 · 공연을 지도에서 한눈에 찾아보세요. 가고 싶은 관광지도 검색할 수 있어요.",
  greeting: "제주에서 문화생활, 어디서 시작할까요?",
};

// 제주 문화생활(전시 · 팝업 · 축제 · 공연) 화면 문구
export const FESTIVAL_TEXT = {
  nav: "문화생활",
  // 표지: 큰 영문 제목 + 한 줄. 잡지 표지처럼 짧게 둡니다.
  coverTitle: "JEJU MOMENT",
  coverSubtitle: "제주에서 보내는 특별한 순간",
  description: "전시와 공연, 영화와 축제, 체험과 숲, 제주의 옛이야기까지. 지금 제주에서 열리는 문화생활을 아홉 갈래로 모았어요.",
  indexHeading: "목차",
  /** 목록 제목: 분류("전시" 등)와 달을 고르면 그에 맞게 */
  listTitle: (category: string | null, month: number | null, when: string | null = null) => {
    const what = category ?? "문화생활";
    if (when) return `${when}에 열리는 ${what}`;
    if (month) return `${month}월에 열리는 ${what}`;
    // 문화공간(서점 · 도서관)은 "곧 열리는" 것이 아니라 늘 운영하는 곳이라 따로 씁니다
    return what === "문화공간" ? "언제든 들를 수 있는 문화공간" : `곧 열리는 ${what}부터`;
  },
  empty: "조건에 맞는 행사가 없어요. 조건을 줄여 보세요.",
  specialtyHeading: "축제에서 만나는 특산품",
  mapHeading: "제주 문화생활 지도",
  mapHint: "핀을 누르면 이름과 기간이 보여요",
  mapNotice:
    "축제 핀은 공공데이터의 개최지 좌표, 전시 · 공연은 공연장 · 미술관마다 핀 하나, 팝업 핀은 화면 확인용 샘플 위치입니다. 끝난 행사는 지도에서 빠집니다. 문화공간(서점 · 도서관 …)은 지도 대신 목록에서 볼 수 있어요. 크게 확대하면 동 경계와 이름이 보여요.",
  // 경계 자료는 CC BY 4.0 이라 출처를 꼭 적어야 합니다(web/scripts/jeju_regions.py).
  mapSource: "읍면동 경계: 통계청 SGIS(공공누리 제1유형) · 가공 vuski/admdongkor(CC BY 4.0)",
  mapSourceUrl: "https://github.com/vuski/admdongkor",
  kindHeading: "분야별로 보기",
  /** 그 분야에 모은 행사가 아직 하나도 없을 때(문화공간 등) */
  genreNone: (label: string) => `아직 모아 둔 「${label}」 소식이 없어요. 새 소식이 생기면 여기에 채워 둘게요.`,
  kindEmpty: (label: string) => `지금 열려 있거나 곧 열리는 ${label}이(가) 없어요.`,
  loading: "문화생활 정보를 불러오는 중이에요...",
  loadError: "문화생활 정보를 불러오지 못했어요.",
  loadErrorHint: "서버(api)가 켜져 있는지 확인한 뒤 다시 불러와 주세요.",
  infoHeading: "더 많은 축제 · 행사 · 전시 정보",
  infoHint: "날짜가 자주 바뀌니 최신 정보는 공식 사이트에서 확인하세요.",
  promoTitle: "이번 달엔 어떤 전시 · 공연 · 축제가 열릴까?",
  promoBody: "공공데이터로 모은 제주 전시 · 공연과 계절 축제를 달별로 살펴보세요.",
  notice:
    "축제는 공공데이터포털 전국문화축제표준데이터(2026년 개최 기록), 전시 · 공연은 제주특별자치도 OpenAPI(제주문화예술진흥원 · 제주돌문화공원 · 전시문화행사정보)에서 가져왔습니다. 팝업은 공공데이터에 없어 이름에 「(샘플)」이 붙은 지어낸 자료입니다. 일정은 바뀔 수 있으니 가기 전에 공식 안내를 확인하세요.",
};

// 문화생활 상세 화면 문구
export const DETAIL_TEXT = {
  back: "← 문화생활 목록",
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
  homeRain: "오늘 제주에 비 소식이 있어요. 실내 전시 · 공연을 골라 봤어요.",
  homeRainLink: "오늘 열린 실내 행사 보기",
  homeWeekendLink: "이번 주말 문화생활 보기",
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
