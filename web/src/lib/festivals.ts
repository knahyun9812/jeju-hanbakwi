// 제주 지역축제 화면에 쓰는 자료 모양과 계산 함수.
// 지금은 서버(api)에 축제 주소가 없어서 아래 FESTIVALS 를 "임시 데이터"로 씁니다.
// 서버에 GET /festivals 가 생기면 이 표는 지우고 lib/api.ts 에서 불러오게 바꿉니다.
// (열리는 달·장소는 화면 구성을 위한 예시입니다. 해마다 날짜가 바뀌니 공식 안내로 다시 확인해야 합니다)

export type FestivalTag = "꽃" | "바다" | "먹거리" | "전통문화" | "특산품" | "해돋이";

export type Festival = {
  id: string;
  name: string;
  region: "제주시" | "서귀포시";
  place: string;
  /** 지도에 찍을 대략의 위치(위도 · 경도). 축제장 한가운데가 아니라 그 마을·장소 근처입니다. */
  lat: number;
  lng: number;
  /** 열리는 달(1~12). 해를 넘기면 [12, 1] 처럼 적습니다. */
  months: number[];
  summary: string;
  highlights: string[]; // 즐길 거리 · 먹거리
  tags: FestivalTag[];
};

export type Specialty = { name: string; season: string; festivalId: string };

/** 위쪽 분류 줄. tag 가 null 이면 "전체". */
export const FESTIVAL_CATEGORIES: { label: string; tag: FestivalTag | null }[] = [
  { label: "전체", tag: null },
  { label: "꽃 축제", tag: "꽃" },
  { label: "바다", tag: "바다" },
  { label: "먹거리", tag: "먹거리" },
  { label: "전통문화", tag: "전통문화" },
  { label: "특산품", tag: "특산품" },
  { label: "해돋이", tag: "해돋이" },
];

export const FESTIVAL_REGIONS = ["전체", "제주시", "서귀포시"] as const;
export type FestivalRegion = (typeof FESTIVAL_REGIONS)[number];

export const FESTIVALS: Festival[] = [
  {
    id: "seongsan-sunrise",
    name: "성산일출축제",
    region: "서귀포시",
    place: "성산읍 성산일출봉 일대",
    lat: 33.459,
    lng: 126.941,
    months: [12, 1],
    summary: "한 해의 마지막 밤과 새해 첫 해를 일출봉 아래에서 함께 맞아요.",
    highlights: ["새해 첫 해맞이", "불꽃놀이", "마을 먹거리 장터"],
    tags: ["해돋이", "전통문화", "먹거리"],
  },
  {
    id: "deulbul",
    name: "제주들불축제",
    region: "제주시",
    place: "애월읍 새별오름",
    lat: 33.366,
    lng: 126.357,
    months: [3],
    summary: "묵은 풀을 태우던 목장 풍습에서 시작된 오름 축제.",
    highlights: ["오름 걷기", "목축 문화 체험", "향토 음식"],
    tags: ["전통문화", "먹거리"],
  },
  {
    id: "cherry",
    name: "제주왕벚꽃축제",
    region: "제주시",
    place: "제주시 전농로 일대",
    lat: 33.508,
    lng: 126.519,
    months: [3, 4],
    summary: "도심 길을 따라 늘어선 왕벚나무 아래를 걷는 봄 축제.",
    highlights: ["벚꽃길 산책", "야간 조명", "거리 공연"],
    tags: ["꽃"],
  },
  {
    id: "canola",
    name: "서귀포유채꽃축제",
    region: "서귀포시",
    place: "표선면 가시리 녹산로",
    lat: 33.378,
    lng: 126.742,
    months: [3, 4],
    summary: "노란 유채꽃과 벚꽃이 함께 피는 드라이브 길 축제.",
    highlights: ["유채꽃 들판", "꽃길 드라이브", "마을 장터"],
    tags: ["꽃", "먹거리"],
  },
  {
    id: "gapado",
    name: "가파도 청보리축제",
    region: "서귀포시",
    place: "대정읍 가파도",
    lat: 33.17,
    lng: 126.272,
    months: [4, 5],
    summary: "배를 타고 들어가 섬 가득한 초록 보리밭을 걷는 축제.",
    highlights: ["보리밭 올레길", "섬 한 바퀴 자전거", "보리 음식"],
    tags: ["꽃", "바다", "특산품"],
  },
  {
    id: "gosari",
    name: "한라산 청정 고사리축제",
    region: "서귀포시",
    place: "남원읍 수망리 일대",
    lat: 33.329,
    lng: 126.685,
    months: [4],
    summary: "봄비 뒤 돋은 고사리를 직접 꺾어 보는 들판 축제.",
    highlights: ["고사리 꺾기", "고사리 음식", "특산품 장터"],
    tags: ["특산품", "먹거리"],
  },
  {
    id: "iho-tewoo",
    name: "이호테우축제",
    region: "제주시",
    place: "이호테우해변",
    lat: 33.498,
    lng: 126.453,
    months: [7, 8],
    summary: "제주 전통 뗏목 '테우'를 타 보고 원담에서 고기를 잡는 여름 바다 축제.",
    highlights: ["테우 타기", "원담 고기 잡기", "해변 공연"],
    tags: ["바다", "전통문화"],
  },
  {
    id: "haenyeo",
    name: "제주해녀축제",
    region: "제주시",
    place: "구좌읍 해녀박물관 일대",
    lat: 33.523,
    lng: 126.861,
    months: [9, 10],
    summary: "바다를 일터로 살아온 해녀들의 노래와 물질 이야기를 만나요.",
    highlights: ["해녀 노래 공연", "해산물 시식", "해녀 옷 체험"],
    tags: ["바다", "전통문화", "먹거리"],
  },
  {
    id: "tamna",
    name: "탐라문화제",
    region: "제주시",
    place: "제주시 탑동 일대",
    lat: 33.516,
    lng: 126.525,
    months: [10],
    summary: "제주 마을마다 이어 온 민속 놀이와 굿, 제주어 공연이 한자리에.",
    highlights: ["민속 거리 행렬", "제주어 말하기", "전통 놀이"],
    tags: ["전통문화"],
  },
  {
    id: "bangeo",
    name: "최남단 방어축제",
    region: "서귀포시",
    place: "대정읍 모슬포항",
    lat: 33.217,
    lng: 126.251,
    months: [11],
    summary: "겨울 바다에서 살이 오른 방어를 맨손으로 잡아 보는 항구 축제.",
    highlights: ["방어 맨손 잡기", "방어회 시식", "수산물 장터"],
    tags: ["바다", "먹거리", "특산품"],
  },
  {
    id: "citrus",
    name: "제주 감귤 축제",
    region: "서귀포시",
    place: "서귀포시 감귤 농장 일대",
    lat: 33.264,
    lng: 126.615,
    months: [11, 12],
    summary: "주황빛으로 물든 귤밭에서 귤을 따고 맛보는 겨울 축제.",
    highlights: ["귤 따기", "감귤 가공품 장터", "귤밭 산책"],
    tags: ["특산품", "먹거리"],
  },
];

export const SPECIALTIES: Specialty[] = [
  { name: "방어", season: "11 ~ 2월", festivalId: "bangeo" },
  { name: "감귤", season: "11 ~ 2월", festivalId: "citrus" },
  { name: "고사리", season: "4 ~ 5월", festivalId: "gosari" },
  { name: "해녀 소라", season: "가을 ~ 봄", festivalId: "haenyeo" },
  { name: "청보리", season: "4 ~ 5월", festivalId: "gapado" },
];

/** 이번 달(1~12)을 제주(한국) 시간으로 셉니다. 서버(UTC)와 브라우저가 다른 달로 보지 않게 합니다. */
export function jejuMonth(now: Date): number {
  return Number(new Intl.DateTimeFormat("en-US", { timeZone: "Asia/Seoul", month: "numeric" }).format(now));
}

/** 그 달에 열리는지 */
export function isHeldIn(festival: Pick<Festival, "months">, month: number): boolean {
  return festival.months.includes(month);
}

/** 이번 달부터 몇 달 뒤에 열리는지(0 = 이번 달). 12월 → 1월은 1달 뒤로 셉니다. */
export function monthsUntil(festival: Pick<Festival, "months">, month: number): number {
  return Math.min(...festival.months.map((m) => (m - month + 12) % 12));
}

/** 열리는 달을 사람이 읽는 글로: [12, 1] → "12 ~ 1월", [10] → "10월" */
export function monthsLabel(festival: Pick<Festival, "months">): string {
  const { months } = festival;
  return months.length === 1 ? `${months[0]}월` : `${months[0]} ~ ${months[months.length - 1]}월`;
}

export type FestivalFilter = {
  tag: FestivalTag | null;
  region: FestivalRegion;
  keyword: string;
  month: number | null; // null = 모든 달
};

/**
 * 분류 · 지역 · 검색어(축제 이름, 장소, 즐길 거리) · 달로 거른 뒤
 * 이번 달에 가까운 순(곧 열리는 축제 먼저)으로 줄 세웁니다.
 */
export function filterFestivals(festivals: Festival[], filter: FestivalFilter, currentMonth: number): Festival[] {
  const keyword = filter.keyword.trim();
  return festivals
    .filter((f) => {
      if (filter.tag && !f.tags.includes(filter.tag)) return false;
      if (filter.region !== "전체" && f.region !== filter.region) return false;
      if (filter.month !== null && !isHeldIn(f, filter.month)) return false;
      if (keyword && ![f.name, f.place, ...f.highlights].join(" ").includes(keyword)) return false;
      return true;
    })
    .sort((a, b) => monthsUntil(a, currentMonth) - monthsUntil(b, currentMonth));
}
