// 제주 전통시장 화면에 쓰는 자료 모양과 계산 함수.
// 지금은 서버(api)에 시장 주소가 없어서 아래 MARKETS 를 "임시 데이터"로 씁니다.
// 서버에 GET /markets 가 생기면 이 표는 지우고 lib/api.ts 에서 불러오게 바꿉니다.
// (장날·위치는 화면 구성을 위한 예시이므로, 실제 서비스 전에 공식 자료로 다시 확인해야 합니다)

export type MarketTag = "오일장" | "상설시장" | "야시장" | "바닷가" | "해산물" | "간식";

export type Market = {
  id: string;
  name: string;
  region: "제주시" | "서귀포시";
  area: string; // 읍·면·동
  /** 오일장이 서는 날의 끝자리(예: [2, 7] → 2·7·12·17·22·27일). 상설시장은 null. */
  marketDays: number[] | null;
  hours: string;
  summary: string;
  foods: string[];
  tags: MarketTag[];
};

export type LocalFood = { name: string; summary: string; marketId: string };

/** 위쪽 분류 줄. tag 가 null 이면 "전체". */
export const MARKET_CATEGORIES: { label: string; tag: MarketTag | null }[] = [
  { label: "전체", tag: null },
  { label: "오일장", tag: "오일장" },
  { label: "상설시장", tag: "상설시장" },
  { label: "야시장", tag: "야시장" },
  { label: "바닷가 시장", tag: "바닷가" },
  { label: "해산물", tag: "해산물" },
  { label: "간식", tag: "간식" },
];

export const REGIONS = ["전체", "제주시", "서귀포시"] as const;
export type RegionFilter = (typeof REGIONS)[number];

export const MARKETS: Market[] = [
  {
    id: "dongmun",
    name: "동문재래시장",
    region: "제주시",
    area: "일도1동",
    marketDays: null,
    hours: "매일 · 저녁엔 야시장",
    summary: "제주에서 가장 오래된 상설시장. 해가 지면 먹거리 야시장이 열려요.",
    foods: ["오메기떡", "흑돼지 꼬치", "귤"],
    tags: ["상설시장", "야시장", "해산물", "간식"],
  },
  {
    id: "olle",
    name: "서귀포매일올레시장",
    region: "서귀포시",
    area: "서귀동",
    marketDays: null,
    hours: "매일",
    summary: "올레길 가까이 있는 지붕 덮인 시장. 비 오는 날 구경하기 좋아요.",
    foods: ["꽁치김밥", "마농 치킨", "귤"],
    tags: ["상설시장", "간식"],
  },
  {
    id: "jeju-five",
    name: "제주민속오일장",
    region: "제주시",
    area: "도두일동",
    marketDays: [2, 7],
    hours: "2·7일 장날 오전~오후",
    summary: "제주에서 가장 큰 오일장. 할망장터에서 직접 기른 채소를 팔아요.",
    foods: ["빙떡", "꿩메밀국수", "제철 나물"],
    tags: ["오일장", "해산물", "간식"],
  },
  {
    id: "seogwipo-five",
    name: "서귀포향토오일장",
    region: "서귀포시",
    area: "동홍동",
    marketDays: [4, 9],
    hours: "4·9일 장날",
    summary: "서귀포 사람들이 장 보러 오는 곳. 감귤과 한라봉이 넉넉해요.",
    foods: ["한라봉", "호떡", "보리빵"],
    tags: ["오일장", "간식"],
  },
  {
    id: "hallim-five",
    name: "한림민속오일장",
    region: "제주시",
    area: "한림읍",
    marketDays: [4, 9],
    hours: "4·9일 장날",
    summary: "한림항 가까운 서쪽 오일장. 갓 잡은 생선이 많이 나와요.",
    foods: ["고등어", "갈치", "순대"],
    tags: ["오일장", "바닷가", "해산물"],
  },
  {
    id: "sehwa-five",
    name: "세화민속오일장",
    region: "제주시",
    area: "구좌읍",
    marketDays: [5, 10],
    hours: "5·10일 장날 오전",
    summary: "바다 바로 앞에 서는 동쪽 오일장. 장 구경 뒤 해변 산책까지.",
    foods: ["당근", "해녀 소라", "도넛"],
    tags: ["오일장", "바닷가", "해산물", "간식"],
  },
  {
    id: "pyoseon-five",
    name: "표선민속오일장",
    region: "서귀포시",
    area: "표선면",
    marketDays: [2, 7],
    hours: "2·7일 장날",
    summary: "작고 정겨운 남동쪽 오일장. 동네 단골들의 수다가 이어져요.",
    foods: ["순대국밥", "옥돔", "떡"],
    tags: ["오일장", "해산물"],
  },
  {
    id: "daejeong-five",
    name: "대정오일장",
    region: "서귀포시",
    area: "대정읍",
    marketDays: [1, 6],
    hours: "1·6일 장날",
    summary: "모슬포항 근처 서남쪽 오일장. 방어철엔 생선 구경이 볼만해요.",
    foods: ["방어", "마늘", "어묵"],
    tags: ["오일장", "바닷가", "해산물"],
  },
  {
    id: "jungmun-five",
    name: "중문향토오일장",
    region: "서귀포시",
    area: "중문동",
    marketDays: [3, 8],
    hours: "3·8일 장날",
    summary: "중문 관광단지 가까운 오일장. 숙소에서 들르기 좋아요.",
    foods: ["귤", "떡볶이", "제철 과일"],
    tags: ["오일장", "간식"],
  },
];

export const LOCAL_FOODS: LocalFood[] = [
  { name: "빙떡", summary: "메밀 반죽에 무채를 말아 담백해요", marketId: "jeju-five" },
  { name: "오메기떡", summary: "차조와 팥으로 만든 제주 떡", marketId: "dongmun" },
  { name: "꽁치김밥", summary: "꽁치 한 마리를 통째로 넣은 김밥", marketId: "olle" },
  { name: "꿩메밀국수", summary: "꿩 육수에 말아 낸 메밀국수", marketId: "jeju-five" },
  { name: "흑돼지 꼬치", summary: "야시장에서 구워 주는 한입 꼬치", marketId: "dongmun" },
  { name: "한라봉", summary: "제철에 오일장에서 가장 싸요", marketId: "seogwipo-five" },
];

/** 오늘 날짜(일)를 제주(한국) 시간으로 셉니다. 서버(UTC)와 브라우저가 다른 날로 보지 않게 합니다. */
export function jejuDayOfMonth(now: Date): number {
  const day = new Intl.DateTimeFormat("en-US", { timeZone: "Asia/Seoul", day: "numeric" }).format(now);
  return Number(day);
}

/**
 * 그날 장이 서는지. 상설시장(marketDays 가 null)은 늘 엽니다.
 * 오일장은 날짜의 끝자리로 봅니다(5·10일장 → 끝자리 5 또는 0).
 * 31일은 장마다 쉬는 곳이 달라 "열림"으로 셈하지 않습니다.
 */
export function isOpenOnDay(market: Pick<Market, "marketDays">, day: number): boolean {
  if (market.marketDays === null) return true;
  if (day === 31) return false;
  return market.marketDays.some((d) => d % 10 === day % 10);
}

/** 장날을 사람이 읽는 글로: [2, 7] → "2·7일장" */
export function marketDaysLabel(market: Pick<Market, "marketDays">): string {
  return market.marketDays === null ? "매일 열림" : `${market.marketDays.join("·")}일장`;
}

export type MarketFilter = {
  tag: MarketTag | null;
  region: RegionFilter;
  keyword: string;
  openTodayOnly: boolean;
};

/** 분류 · 지역 · 검색어(시장 이름, 동네, 먹거리) · 오늘 장날로 거릅니다. */
export function filterMarkets(markets: Market[], filter: MarketFilter, today: number): Market[] {
  const keyword = filter.keyword.trim();
  return markets.filter((m) => {
    if (filter.tag && !m.tags.includes(filter.tag)) return false;
    if (filter.region !== "전체" && m.region !== filter.region) return false;
    if (filter.openTodayOnly && !isOpenOnDay(m, today)) return false;
    if (keyword) {
      const haystack = [m.name, m.area, ...m.foods].join(" ");
      if (!haystack.includes(keyword)) return false;
    }
    return true;
  });
}
