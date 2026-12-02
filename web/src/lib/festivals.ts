// 제주 문화생활(축제 · 팝업 · 전시 · 공연) 화면에 쓰는 자료 모양과 계산 함수(화면 없이 테스트하는 순수 함수).
//
// 자료는 서버(api)의 GET /festivals 에서 받습니다(lib/api.ts → hooks/useFestivals.ts).
// 서버는 로컬 도커 DB 의 festivals 테이블을 읽고, 그 테이블에는 supabase/seed_festivals.sql 로
// 공공데이터포털 "전국문화축제표준데이터"의 제주 축제 16곳을 넣었습니다. 사진은 CC0 · 퍼블릭 도메인만 씁니다.
//
// 전시 · 공연은 제주특별자치도 OpenAPI(제주문예회관 · 제주돌문화공원)에서 만든 supabase/seed_culture.sql 입니다.
//
// 축제와 나머지의 차이: 축제는 해마다 비슷한 때 다시 열리므로 "달(months)"로 셉니다(올해 날짜는 lastHeld 에 남김).
// 팝업 · 전시 · 공연은 한 번 정해진 날짜에 열리므로 "기간(dates)"으로 세고, 끝나면 목록·지도에서 숨깁니다.

import { daysFor, isOnDay, type When } from "./when";

/** 분야. 서버의 kind 와 같습니다(docs/api.md). */
export type FestivalKind = "festival" | "popup" | "exhibition" | "performance" | "sport" | "space";

/**
 * "분야별로 보기"의 칸. 서버의 genre 와 같습니다(docs/api.md · api/services/genre.py).
 * kind 는 "기간을 어떻게 읽는지"(해마다 · 한 번), genre 는 "무엇을 하러 가는지"입니다.
 */
export type FestivalGenre = "art" | "music" | "film" | "festival" | "hobby" | "space" | "nature" | "heritage" | "popup";

/** 분야 아홉 칸(화면 글). 순서 = 버튼 순서. hint 는 칸 아래 작은 설명 */
export const GENRES: { genre: FestivalGenre; label: string; hint: string }[] = [
  { genre: "art", label: "전시·예술", hint: "미술관, 갤러리, 전시" },
  { genre: "music", label: "공연·음악", hint: "콘서트, 연극, 버스킹" },
  { genre: "film", label: "영화·영상", hint: "영화제, 독립영화" },
  { genre: "festival", label: "축제·행사", hint: "지역축제, 플리마켓" },
  { genre: "hobby", label: "체험·취미", hint: "원데이클래스, 공예" },
  { genre: "space", label: "문화공간", hint: "서점, 복합문화공간" },
  { genre: "nature", label: "자연·야외", hint: "숲, 요가, 생태체험" },
  { genre: "heritage", label: "전통·역사", hint: "제주 향토문화, 역사" },
  { genre: "popup", label: "팝업", hint: "기간 한정 팝업스토어" },
];

export function genreLabel(genre: FestivalGenre): string {
  return GENRES.find((g) => g.genre === genre)?.label ?? "";
}

/** 예전 주소(?kind=exhibition)를 새 칸으로 옮길 때 씁니다. 서버의 KIND_GENRE 와 같습니다. */
export const KIND_GENRE: Record<FestivalKind, FestivalGenre> = {
  exhibition: "art",
  performance: "music",
  festival: "festival",
  sport: "nature",
  popup: "popup",
  space: "space",
};

/** 주소의 ?genre=art 같은 글 → 칸(모르는 값이면 null) */
export function parseGenre(value: string | null | undefined): FestivalGenre | null {
  return GENRES.some((g) => g.genre === value) ? (value as FestivalGenre) : null;
}

export type FestivalTag = "팝업" | "전시" | "공연" | "꽃" | "바다" | "먹거리" | "전통문화" | "특산품";

/** 기간. 날짜는 "2026-12-05" 처럼 적습니다(글자 그대로 크기 비교가 됩니다). */
export type PopupDates = { start: string; end: string };

/**
 * 지도 핀 · 카드에 그릴 픽토그램 이름. 축제는 그 축제를 대표하는 것(자리돔 → 물고기, 감귤꽃 → 귤),
 * 팝업은 모두 "store"(가게), 전시는 "palette", 공연은 "theater". 이름 → 실제 아이콘 연결은 components/festivalIcons.ts 한 곳에서 합니다.
 */
export type FestivalIcon =
  | "blossom"
  | "flower"
  | "wheat"
  | "sprout"
  | "waves"
  | "drama"
  | "music"
  | "landmark"
  | "sparkles"
  | "fish"
  | "citrus"
  | "store"
  | "palette"
  | "theater"
  | "trophy"
  | "book"
  | "library";

/**
 * 카드 사진. 축제 · 팝업은 CC0 · 퍼블릭 도메인 사진(Wikimedia Commons),
 * 전시 · 공연은 공공데이터(제주특별자치도 OpenAPI)가 함께 주는 포스터입니다. 출처(page)와 라이선스를 카드에 보여 줍니다.
 */
export type FestivalImage = { src: string; alt: string; license: string; page?: string };

/**
 * 공공데이터가 준 행사 포스터인지(세로 포스터라 자르지 않고 통째로 보여 줌).
 * 포스터가 없는 전시 · 공연에 붙인 Wikimedia 분위기 사진은 포스터가 아닙니다.
 */
export function isPoster(festival: Pick<Festival, "kind" | "image">): boolean {
  return (festival.kind === "exhibition" || festival.kind === "performance") && festival.image?.license === "공공데이터";
}

/** 사진 출처 이름: Wikimedia 사진이면 "Wikimedia Commons", 그 밖(공공데이터 포스터)은 "제주특별자치도" */
export function photoSource(image: Pick<FestivalImage, "page">): string {
  return image.page?.includes("wikimedia.org") ? "Wikimedia Commons" : "제주특별자치도";
}

export type Festival = {
  id: string;
  kind: FestivalKind;
  /** 분야별로 보기 칸 */
  genre: FestivalGenre;
  icon: FestivalIcon;
  name: string;
  region: "제주시" | "서귀포시";
  place: string;
  /** 지도에 찍을 위치(위도 · 경도). 축제는 공공데이터의 좌표 그대로입니다. */
  lat: number;
  lng: number;
  /** 열리는 달(1~12). 해를 넘기면 [12, 1]. 서버가 기간에서 계산해 줍니다. */
  months: number[];
  /** 팝업 · 전시 · 공연만 있음. 없으면 해마다 열리는 축제입니다. */
  dates?: PopupDates;
  /** 축제만 있음. 공공데이터에 적힌 올해 개최 기간(내년 날짜는 공식 안내로 다시 확인해야 합니다). */
  lastHeld?: PopupDates;
  /** 공식 안내 주소(공공데이터에 있을 때만) */
  homepage?: string;
  summary: string;
  highlights: string[]; // 즐길 거리 · 먹거리
  tags: FestivalTag[];
  /** 카드 사진. 없으면 분류 색 + 픽토그램 "대체 그림"을 그립니다. */
  image?: FestivalImage;
  /** 실내 true · 야외 false · 모름 null(없으면 모름). 비 오는 날 실내 추천에 씁니다. */
  indoor?: boolean | null;
};

/** 특산품 줄. festivalId 로 서버에서 받은 축제와 이어 붙입니다(그 축제가 없으면 이름만 보임). */
export type Specialty = { name: string; season: string; festivalId: string };

/** 분야 이름(화면 글). 홈의 네 버튼 · 분류 줄 · 카드 표시가 함께 씁니다. 순서 = 버튼 순서. */
export const KIND_LABELS: { kind: FestivalKind; label: string }[] = [
  { kind: "exhibition", label: "전시" },
  { kind: "popup", label: "팝업" },
  { kind: "festival", label: "축제" },
  { kind: "performance", label: "공연" },
  { kind: "sport", label: "스포츠" },
  { kind: "space", label: "문화공간" },
];

/**
 * 문화공간(서점 · 도서관 · 복합문화공간)처럼 기간 없이 늘 열려 있는 곳인지.
 * 서버는 dates · lastHeld 를 비우고 months 를 1~12 로 줍니다(docs/api.md).
 */
export function isAlwaysOpen(festival: { kind?: FestivalKind }): boolean {
  return festival.kind === "space";
}

/** 늘 열린 곳의 기간 글 */
export const ALWAYS_OPEN_LABEL = "상시 운영";

/** 스포츠는 가까운 것만 보여 줍니다: 이번 달부터 이 달 수 안에 열리는 것 (너무 먼 일정은 숨김) */
export const SPORT_WINDOW_MONTHS = 2;

/** 지금 보여 줄 스포츠인지(스포츠가 아니면 늘 true). 오늘을 모르면(서버에서 그리는 중) 숨기지 않습니다. */
export function isShownNow(festival: Pick<Festival, "kind" | "months">, today: string | null): boolean {
  if (festival.kind !== "sport" || today === null) return true;
  return monthsUntil(festival, monthOf(today)) <= SPORT_WINDOW_MONTHS;
}

export function kindLabel(kind: FestivalKind): string {
  return KIND_LABELS.find((k) => k.kind === kind)?.label ?? "";
}

/**
 * 위쪽 분류 줄. 앞쪽은 분야 아홉 칸(genre), 뒤쪽은 축제의 성격(tag)으로 거릅니다. 둘 다 null 이면 "전체".
 * label 이 곧 고른 칸을 알아보는 이름입니다. (전통문화는 「전통·역사」 칸이 맡아서 태그 칸에서 뺐습니다)
 */
export type FestivalCategory = { label: string; genre: FestivalGenre | null; tag: FestivalTag | null };

export const FESTIVAL_CATEGORIES: FestivalCategory[] = [
  { label: "전체", genre: null, tag: null },
  ...GENRES.map(({ genre, label }) => ({ label, genre, tag: null })),
  { label: "꽃 축제", genre: null, tag: "꽃" },
  { label: "바다", genre: null, tag: "바다" },
  { label: "먹거리", genre: null, tag: "먹거리" },
  { label: "특산품", genre: null, tag: "특산품" },
];

/** 주소의 ?kind=exhibition 같은 글 → 분야(모르는 값이면 null) */
export function parseKind(value: string | null | undefined): FestivalKind | null {
  return KIND_LABELS.some((k) => k.kind === value) ? (value as FestivalKind) : null;
}

export const FESTIVAL_REGIONS = ["전체", "제주시", "서귀포시"] as const;
export type FestivalRegion = (typeof FESTIVAL_REGIONS)[number];

export const SPECIALTIES: Specialty[] = [
  { name: "부시리", season: "1 ~ 2월", festivalId: "busiri" },
  { name: "고사리", season: "4 ~ 5월", festivalId: "gosari" },
  { name: "청보리", season: "4 ~ 5월", festivalId: "gapado" },
  { name: "자리돔", season: "5 ~ 6월", festivalId: "bomok-jaridom" },
  { name: "메밀", season: "6월 · 10월", festivalId: "memil" },
  { name: "감귤", season: "11 ~ 2월", festivalId: "hyodon-citrus-blossom" },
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

/** 날짜가 정해진 것(팝업 · 전시 · 공연)인지. 축제는 달로만 셉니다. */
export function isDated(festival: Pick<Festival, "dates">): boolean {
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
export function periodLabel(festival: Pick<Festival, "months" | "dates"> & { kind?: FestivalKind }): string {
  if (isAlwaysOpen(festival)) return ALWAYS_OPEN_LABEL;
  if (festival.dates) {
    const { start, end } = festival.dates;
    // 하루만 하는 공연은 "12.5" 처럼 날짜 하나로
    return start === end ? shortDate(start) : `${shortDate(start)} ~ ${shortDate(end)}`;
  }
  return monthsLabel(festival);
}

/** 축제의 공공데이터 개최 기록: "2026년 4.4 ~ 4.5 열림", 하루만이면 "2026년 1.1 열림". 기록이 없으면 null. */
export function lastHeldLabel(festival: Pick<Festival, "lastHeld">): string | null {
  const held = festival.lastHeld;
  if (!held) return null;
  const range = held.start === held.end ? shortDate(held.start) : `${shortDate(held.start)} ~ ${shortDate(held.end)}`;
  return `${held.start.slice(0, 4)}년 ${range} 열림`;
}

/** 카드 위 작은 표시. 팝업은 날짜로, 축제는 달로 셉니다. 알릴 것이 없으면 null. */
export function cardBadge(festival: Pick<Festival, "months" | "dates"> & { kind?: FestivalKind }, today: string | null): string | null {
  if (isAlwaysOpen(festival)) return "언제든 열려 있어요";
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
  genre: FestivalGenre | null; // null = 모든 분야
  tag: FestivalTag | null;
  region: FestivalRegion;
  keyword: string;
  month: number | null; // null = 모든 달
  /** 언제: "today" · "weekend" · "2026-12-05". null = 언제든 (lib/when.ts) */
  when?: When;
  /** true 면 실내 행사만 (비 오는 날) */
  indoorOnly?: boolean;
};

/**
 * 끝난 팝업을 빼고, 분류 · 지역 · 검색어(이름, 장소, 즐길 거리) · 달로 거른 뒤
 * 이번 달에 가까운 순(곧 열리는 것 먼저)으로 줄 세웁니다.
 * today 가 null 이면(서버에서 그리는 중이라 아직 모름) 끝난 팝업을 가리지 않고 1월 기준으로 줄 세웁니다.
 */
export function filterFestivals(festivals: Festival[], filter: FestivalFilter, today: string | null): Festival[] {
  const keyword = filter.keyword.trim();
  const currentMonth = today === null ? 1 : monthOf(today);
  const days = daysFor(filter.when ?? null, today); // 오늘 · 이번 주말 · 고른 날 (null = 언제든)
  return festivals
    .filter((f) => {
      if (today !== null && isEnded(f, today)) return false;
      if (!isShownNow(f, today)) return false; // 먼 스포츠 일정은 숨김
      if (filter.genre && f.genre !== filter.genre) return false;
      if (filter.tag && !f.tags.includes(filter.tag)) return false;
      if (filter.region !== "전체" && f.region !== filter.region) return false;
      if (filter.month !== null && !isHeldIn(f, filter.month)) return false;
      if (days && !days.some((day) => isOnDay(f, day))) return false;
      if (filter.indoorOnly && f.indoor !== true) return false;
      if (keyword && ![f.name, f.place, ...f.highlights].join(" ").includes(keyword)) return false;
      return true;
    })
    // 늘 열린 문화공간은 맨 뒤(행사를 가리지 않게). 그다음 이번 달에 가까운 순,
    // 같은 달이면 날짜가 있는 팝업끼리는 먼저 시작하는 것부터(축제는 날짜가 없어 원래 순서대로).
    .sort(
      (a, b) =>
        Number(isAlwaysOpen(a)) - Number(isAlwaysOpen(b)) ||
        monthsUntil(a, currentMonth) - monthsUntil(b, currentMonth) ||
        (a.dates && b.dates ? a.dates.start.localeCompare(b.dates.start) : 0),
    );
}
