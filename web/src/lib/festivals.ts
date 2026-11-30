// 제주 지역축제 · 팝업 화면에 쓰는 자료 모양과 계산 함수.
// 지금은 서버(api)에 축제 주소가 없어서 아래 FESTIVALS 를 "임시 데이터"로 씁니다.
// 서버에 GET /festivals 가 생기면 이 표는 지우고 lib/api.ts 에서 불러오게 바꿉니다.
// (열리는 달·장소는 화면 구성을 위한 예시입니다. 해마다 날짜가 바뀌니 공식 안내로 다시 확인해야 합니다)
//
// 축제와 팝업의 차이: 축제는 해마다 같은 달에 다시 열리므로 "달(months)"만 적습니다.
// 팝업은 한 번만 정해진 날짜에 열리므로 "기간(dates)"을 함께 적고, 끝나면 목록·지도에서 숨깁니다.

export type FestivalTag = "팝업" | "크리스마스" | "꽃" | "바다" | "먹거리" | "전통문화" | "특산품" | "해돋이";

/** 팝업의 기간. 날짜는 "2026-12-05" 처럼 적습니다(글자 그대로 크기 비교가 됩니다). */
export type PopupDates = { start: string; end: string };

/**
 * 지도 핀 · 카드에 그릴 픽토그램 이름. 축제는 그 축제를 대표하는 것(방어 → 물고기, 감귤 → 귤),
 * 팝업은 모두 "store"(가게). 이름 → 실제 아이콘 연결은 components/festivalIcons.ts 한 곳에서 합니다.
 */
export type FestivalIcon =
  | "sunrise"
  | "flame"
  | "blossom"
  | "flower"
  | "wheat"
  | "sprout"
  | "sailboat"
  | "shell"
  | "drama"
  | "fish"
  | "citrus"
  | "store";

export type Festival = {
  id: string;
  icon: FestivalIcon;
  name: string;
  region: "제주시" | "서귀포시";
  place: string;
  /** 지도에 찍을 대략의 위치(위도 · 경도). 축제장 한가운데가 아니라 그 마을·장소 근처입니다. */
  lat: number;
  lng: number;
  /** 열리는 달(1~12). 해를 넘기면 [12, 1] 처럼 적습니다. 팝업은 monthsBetween 으로 기간에서 만듭니다. */
  months: number[];
  /** 팝업만 있음. 없으면 해마다 열리는 축제입니다. */
  dates?: PopupDates;
  summary: string;
  highlights: string[]; // 즐길 거리 · 먹거리
  tags: FestivalTag[];
};

/** 기간에 걸친 달 목록: 2026-11-20 ~ 2027-01-04 → [11, 12, 1] */
export function monthsBetween(start: string, end: string): number[] {
  const months: number[] = [];
  let year = Number(start.slice(0, 4));
  let month = Number(start.slice(5, 7));
  const endYear = Number(end.slice(0, 4));
  const endMonth = Number(end.slice(5, 7));
  while (year < endYear || (year === endYear && month <= endMonth)) {
    months.push(month);
    month += 1;
    if (month > 12) {
      month = 1;
      year += 1;
    }
  }
  return months;
}

/** 팝업 하나를 만듭니다. 달(months)은 기간에서 자동으로 채우고, "팝업" 분류와 가게 아이콘을 붙입니다. */
function popup(
  item: Omit<Festival, "icon" | "months" | "dates" | "tags"> & { dates: PopupDates; tags: FestivalTag[] },
): Festival {
  return { ...item, icon: "store", months: monthsBetween(item.dates.start, item.dates.end), tags: ["팝업", ...item.tags] };
}

export type Specialty = { name: string; season: string; festivalId: string };

/** 위쪽 분류 줄. tag 가 null 이면 "전체". */
export const FESTIVAL_CATEGORIES: { label: string; tag: FestivalTag | null }[] = [
  { label: "전체", tag: null },
  { label: "팝업", tag: "팝업" },
  { label: "크리스마스", tag: "크리스마스" },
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
    icon: "sunrise",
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
    icon: "flame",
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
    icon: "blossom",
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
    icon: "flower",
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
    icon: "wheat",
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
    icon: "sprout",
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
    icon: "sailboat",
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
    icon: "shell",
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
    icon: "drama",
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
    icon: "fish",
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
    icon: "citrus",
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

  // ── 기간 한정 팝업 (이름 · 기간 · 장소 모두 화면 구성을 위해 지어낸 예시입니다) ──
  popup({
    id: "character-popup",
    name: "애니메이션 캐릭터 팝업스토어 (예시)",
    region: "제주시",
    place: "제주시 노형동 쇼핑몰 일대",
    lat: 33.485,
    lng: 126.48,
    dates: { start: "2026-11-20", end: "2027-01-04" },
    summary: "인기 애니메이션 캐릭터 굿즈와 포토존이 기간 한정으로 열리는 팝업이에요.",
    highlights: ["한정 굿즈", "캐릭터 포토존", "스탬프 투어"],
    tags: [],
  }),
  popup({
    id: "christmas-market",
    name: "제주 크리스마스 마켓 (예시)",
    region: "제주시",
    place: "제주시 원도심 일대",
    lat: 33.511,
    lng: 126.53,
    dates: { start: "2026-12-05", end: "2026-12-25" },
    summary: "트리 조명 아래 손뜨개 · 감귤 소품 가게와 따뜻한 먹거리가 모이는 연말 장터.",
    highlights: ["트리 점등", "핸드메이드 소품", "따뜻한 음료"],
    tags: ["크리스마스", "먹거리"],
  }),
  popup({
    id: "citrus-santa",
    name: "감귤 산타 포토존 팝업 (예시)",
    region: "서귀포시",
    place: "서귀포시 원도심 일대",
    lat: 33.247,
    lng: 126.563,
    dates: { start: "2026-12-01", end: "2026-12-31" },
    summary: "산타 모자를 쓴 감귤 캐릭터와 사진을 찍고 귤 간식을 맛보는 연말 팝업.",
    highlights: ["포토존", "귤 간식", "엽서 만들기"],
    tags: ["크리스마스", "특산품"],
  }),
  popup({
    id: "winter-sea-goods",
    name: "겨울 바다 캐릭터 굿즈 팝업 (예시)",
    region: "제주시",
    place: "애월읍 해안 카페거리",
    lat: 33.463,
    lng: 126.31,
    dates: { start: "2026-12-10", end: "2027-01-15" },
    summary: "바다 동물 캐릭터 굿즈를 파는 바닷가 카페 속 작은 팝업.",
    highlights: ["캐릭터 굿즈", "오션뷰 카페", "겨울 한정 음료"],
    tags: ["바다"],
  }),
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

/** 오늘 날짜를 제주(한국) 시간으로 "2026-11-30" 모양으로. 팝업 기간과 글자 그대로 비교합니다. */
export function jejuToday(now: Date): string {
  // en-CA 형식이 "연-월-일" 순서라서 따로 이어 붙이지 않아도 됩니다.
  return new Intl.DateTimeFormat("en-CA", { timeZone: "Asia/Seoul", year: "numeric", month: "2-digit", day: "2-digit" }).format(now);
}

/** "2026-11-30" → 11 */
export function monthOf(date: string): number {
  return Number(date.slice(5, 7));
}

export function isPopup(festival: Pick<Festival, "dates">): boolean {
  return festival.dates !== undefined;
}

/** 이미 끝난 팝업인지(축제는 해마다 열리므로 끝나지 않음) */
export function isEnded(festival: Pick<Festival, "dates">, today: string): boolean {
  return festival.dates !== undefined && festival.dates.end < today;
}

/** 오늘 열려 있는 팝업인지 */
export function isOpenToday(festival: Pick<Festival, "dates">, today: string): boolean {
  return festival.dates !== undefined && festival.dates.start <= today && today <= festival.dates.end;
}

/** "2026-12-05" → "12.5" */
function shortDate(date: string): string {
  return `${Number(date.slice(5, 7))}.${Number(date.slice(8, 10))}`;
}

/** 카드 · 지도에 쓰는 기간 글: 팝업 "12.5 ~ 12.25", 축제 "3 ~ 4월" */
export function periodLabel(festival: Pick<Festival, "months" | "dates">): string {
  if (festival.dates) return `${shortDate(festival.dates.start)} ~ ${shortDate(festival.dates.end)}`;
  return monthsLabel(festival);
}

/** 카드 위 작은 표시. 팝업은 날짜로, 축제는 달로 셉니다. 알릴 것이 없으면 null. */
export function cardBadge(festival: Pick<Festival, "months" | "dates">, today: string | null): string | null {
  if (today === null) return festival.dates ? "기간 한정" : null;
  if (festival.dates) {
    if (isOpenToday(festival, today)) return "지금 열려 있어요";
    if (monthsUntil(festival, monthOf(today)) <= 1) return `${shortDate(festival.dates.start)} 시작`;
    return "기간 한정";
  }
  const left = monthsUntil(festival, monthOf(today));
  if (left === 0) return "이번 달 열려요";
  if (left === 1) return "다음 달 열려요";
  return null;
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
 * 끝난 팝업을 빼고, 분류 · 지역 · 검색어(이름, 장소, 즐길 거리) · 달로 거른 뒤
 * 이번 달에 가까운 순(곧 열리는 것 먼저)으로 줄 세웁니다.
 * today 가 null 이면(서버에서 그리는 중이라 아직 모름) 끝난 팝업을 가리지 않고 1월 기준으로 줄 세웁니다.
 */
export function filterFestivals(festivals: Festival[], filter: FestivalFilter, today: string | null): Festival[] {
  const keyword = filter.keyword.trim();
  const currentMonth = today === null ? 1 : monthOf(today);
  return festivals
    .filter((f) => {
      if (today !== null && isEnded(f, today)) return false;
      if (filter.tag && !f.tags.includes(filter.tag)) return false;
      if (filter.region !== "전체" && f.region !== filter.region) return false;
      if (filter.month !== null && !isHeldIn(f, filter.month)) return false;
      if (keyword && ![f.name, f.place, ...f.highlights].join(" ").includes(keyword)) return false;
      return true;
    })
    // 같은 달이면 날짜가 있는 팝업끼리는 먼저 시작하는 것부터(축제는 날짜가 없어 원래 순서대로).
    .sort(
      (a, b) =>
        monthsUntil(a, currentMonth) - monthsUntil(b, currentMonth) ||
        (a.dates && b.dates ? a.dates.start.localeCompare(b.dates.start) : 0),
    );
}
