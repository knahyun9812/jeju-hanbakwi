// 특별한 제주(오일장 · 오름 · 해수욕장 · 올레길 · 향토음식 · 신화와 박물관) 화면 계산.
// 지도 · 카드 그리기와 떼어 두어 화면 없이 테스트합니다. 날짜는 "2026-12-03" 글자(제주 날짜), 모르면 null.
import { LOCAL_SECTIONS, type LocalPlace, type LocalSection } from "./api";
import type { FestivalPin } from "./festivalMap";
import { marketDayLabel, marketDaysText, nextMarketDay } from "./marketDay";

/** 칸 색(globals.css 의 --local-*) */
export function sectionColor(section: LocalSection): string {
  return `var(--local-${section})`;
}

/** 주소의 ?section= 값 → 칸. 모르는 값이면 맨 앞 칸(오일장) */
export function parseSection(value: string | null | undefined): LocalSection {
  return LOCAL_SECTIONS.find((s) => s === value) ?? "market";
}

export function sectionHref(section: LocalSection): string {
  return `/special?section=${section}`;
}

/** 칸마다 몇 곳인지(칩 옆 숫자) */
export function countBySection(places: LocalPlace[]): Record<LocalSection, number> {
  const counts = Object.fromEntries(LOCAL_SECTIONS.map((s) => [s, 0])) as Record<LocalSection, number>;
  for (const p of places) counts[p.section] += 1;
  return counts;
}

/** 다음 장날: 오늘을 알면 오늘로 다시 세고(자정을 넘겨 낡지 않게), 모르면 서버 값 */
export function placeNextMarketDay(place: LocalPlace, today: string | null): string | null {
  if (!place.market_days) return null;
  return today ? nextMarketDay(today, place.market_days) : place.next_market_day;
}

/** 오늘 서는 장인지 */
export function isOpenToday(place: LocalPlace, today: string | null): boolean {
  return today !== null && placeNextMarketDay(place, today) === today;
}

/** 오일장 줄 세우기: 다음 장날이 가까운 순(오늘 서는 장이 맨 위), 같으면 이름 순 */
export function sortMarkets(places: LocalPlace[], today: string | null): LocalPlace[] {
  const key = (p: LocalPlace) => placeNextMarketDay(p, today) ?? "9999";
  return [...places].sort((a, b) => key(a).localeCompare(key(b)) || a.name.localeCompare(b.name, "ko"));
}

/** 카드 · 말풍선의 한 줄. 오일장은 "장날 2 · 7일 · 오늘 열려요", 올레길은 "15.1km · 4~5시간 · 시점 → 종점", 나머지는 소개 한 줄 */
export function placeLine(place: LocalPlace, today: string | null): string {
  if (place.market_days) {
    const days = `장날 ${marketDaysText(place.market_days)}`;
    const next = today ? marketDayLabel(placeNextMarketDay(place, today), today) : "";
    return next ? `${days} · ${next}` : days;
  }
  if (place.course) {
    const { distance_km, hours, start, end } = place.course;
    // 원본에 도착지가 빈 코스(18-2)가 있어 그때는 출발지만
    return `${distance_km}km · ${hours} · ${end ? `${start} → ${end}` : start}`;
  }
  return place.summary;
}

/** 칸 안의 작은 거르개 하나: 칩 이름과 맞는지 가리는 규칙 */
export type PlaceFilter = { key: string; label: string; match: (place: LocalPlace) => boolean };

/** 향토음식 메뉴 묶음. 국은 "고기국수"까지 걸리지 않게 「국」 뒤에 「수」가 오지 않는 것만 */
const MENU_GROUPS = [
  { label: "갈치", test: /갈치/ },
  { label: "고등어", test: /고등어/ },
  { label: "국", test: /국(?!수)/ },
  { label: "물회", test: /물회/ },
  { label: "고기", test: /고기|돼지/ },
];

/** 칸마다 거르개(맨 앞 「전체」는 화면이 붙임). 거르개가 없는 칸은 빈 목록 */
export const SECTION_FILTERS: Record<LocalSection, PlaceFilter[]> = {
  market: [],
  // 걷기 부담은 서버가 비고(땅에서 꼭대기까지 높이)로 나눈 것: 50m 이하 · 150m 이하 · 그보다 높음
  oreum: ["가볍게", "보통", "땀 좀 나요"].map((effort) => ({
    key: effort,
    label: effort,
    match: (p: LocalPlace) => p.oreum?.effort === effort,
  })),
  // 붐빔 정도는 서버가 지난해 이용객 수로 나눈 것(5만 명 미만 = 한적해요)
  beach: [{ key: "quiet", label: "한적한 곳", match: (p: LocalPlace) => p.beach?.crowd === "한적해요" }],
  olle: [
    { key: "short", label: "짧은 길(10km 이하)", match: (p: LocalPlace) => p.course !== null && p.course.distance_km <= 10 },
    { key: "island", label: "섬 코스", match: (p: LocalPlace) => p.course?.island === true }, // 우도 · 가파도 · 추자도
  ],
  // 대표 메뉴 글이 가게마다 제각각("고등어(구이·조림)", "갈치조림")이라 낱말 묶음으로 거릅니다
  food: MENU_GROUPS.map(({ label, test }) => ({
    key: label,
    label,
    match: (p: LocalPlace) => (p.menus ?? []).some((menu) => test.test(menu)),
  })),
  // 해녀 · 4·3 은 처음에는 칸 대신 이 안의 거르개로 둡니다(기획 7절). 서버 태그를 그대로 씀
  myth: [
    { key: "신화", label: "신화", match: (p: LocalPlace) => p.tags.includes("신화") },
    { key: "해녀", label: "해녀", match: (p: LocalPlace) => p.tags.includes("해녀") },
    { key: "4·3", label: "4·3", match: (p: LocalPlace) => p.tags.includes("4·3") },
    { key: "무료", label: "무료 관람", match: (p: LocalPlace) => p.tags.includes("무료") },
  ],
};

/** 고른 거르개로 거르기. key 가 null 이거나 그 칸에 없는 거르개면 그대로 */
export function applyFilter(places: LocalPlace[], section: LocalSection, key: string | null): LocalPlace[] {
  const filter = SECTION_FILTERS[section].find((f) => f.key === key);
  return filter ? places.filter(filter.match) : places;
}

/** 해수욕 철(6~8월)인지. 개장 기간은 해마다 공고로 바뀌어 데이터에 없으므로 달로만 봅니다. */
export function isBeachSeason(today: string | null): boolean {
  if (today === null) return false;
  const month = Number(today.slice(5, 7));
  return month >= 6 && month <= 8;
}

/** 상세 화면 주소 */
export function localDetailHref(id: string): string {
  return `/special/${encodeURIComponent(id)}`;
}

/** 지도 핀. 색은 칸 색, 오늘 서는 장은 크게(맨 위에 그려지게 뒤로 보냄) */
export function localPins(places: LocalPlace[], today: string | null): FestivalPin[] {
  const pins = places.map(
    (p): FestivalPin => ({
      id: p.id,
      name: p.name,
      place: p.address || p.region,
      lat: p.lat,
      lng: p.lng,
      period: placeLine(p, today),
      label: null,
      shape: "round",
      icon: p.icon,
      genre: "nature", // 색은 아래 color 가 정함(분야 없음)
      status: "always",
      links: [{ label: "자세히 보기", href: localDetailHref(p.id) }],
      color: sectionColor(p.section),
      big: isOpenToday(p, today),
    }),
  );
  return pins.sort((a, b) => Number(a.big) - Number(b.big));
}
