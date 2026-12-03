// "제주 문화생활 지도"(첫 화면)에 쓰는 계산. 지도 그리기(Leaflet)와 떼어 두어 화면 없이 테스트합니다.
import {
  isEnded,
  isDated,
  isShownNow,
  genreLabel,
  KIND_GENRE,
  kindLabel,
  monthOf,
  monthsUntil,
  periodLabel,
  type Festival,
  type FestivalGenre,
  type FestivalIcon,
  type FestivalKind,
} from "./festivals";

/** 핀 크기 · 흐림을 정하는 시기: 이번 달(크게) · 다음 달 · 그 뒤(흐리게), 그리고 늘 열린 문화공간(서점 · 도서관 …). 핀 색은 분야(genre) */
export type PinStatus = "now" | "soon" | "later" | "always";

/** 핀 말풍선 맨 아래 "목록에서 보기" 링크들 */
export type PinLink = { label: string; href: string };

export type FestivalPin = {
  id: string;
  name: string;
  place: string;
  lat: number;
  lng: number;
  period: string; // "3 ~ 4월" · "12.5 ~ 12.25" · 공연장 핀은 "전시 3 · 공연 12"
  /** 말풍선 이름 위 작은 글("기간 한정 팝업" 등). 축제는 null */
  label: string | null;
  /** 축제는 동그라미, 날짜가 정해진 것(팝업 · 전시 · 공연)은 둥근 네모 */
  shape: "round" | "square";
  icon: FestivalIcon; // 핀 안에 그릴 픽토그램
  /** 핀 색을 정하는 분야(globals.css 의 --genre-*) */
  genre: FestivalGenre;
  status: PinStatus;
  links: PinLink[];
  /** 특별한 제주 핀: 분야 대신 칸 색(globals.css 의 --local-*)으로 칠합니다 */
  color?: string;
  /** 크게 그릴 핀(오늘 열리는 오일장). 축제 핀은 status 가 "now" 면 큼 */
  big?: boolean;
};

/** 제주도 전체가 한 화면에 들어오는 범위(남서쪽 · 북동쪽). 가파도 · 성산까지 들어옵니다. */
export const JEJU_BOUNDS: [[number, number], [number, number]] = [
  [33.15, 126.15],
  [33.57, 126.97],
];

/**
 * 지도를 끌어도 나갈 수 없는 바깥 테두리. 제주도만 보이게 하려고 육지(전남 해안, 북위 34도 부근)는 넣지 않습니다.
 * JEJU_BOUNDS 보다 조금 넓게 잡아 마라도 · 우도 끝의 핀도 화면 가운데로 옮겨 볼 수 있게 합니다.
 */
export const JEJU_MAX_BOUNDS: [[number, number], [number, number]] = [
  [33.05, 125.95],
  [33.67, 127.15],
];

/** 가장 크게 확대할 수 있는 단계. 그림 지도라 더 크게 보면 빈 풀밭만 넓어집니다. 핀이 겹친 시내도 이 정도면 나뉘어 보입니다. */
export const MAP_MAX_ZOOM = 13;

/** 한 곳의 상세 화면 주소 */
export function detailHref(id: string): string {
  return `/festivals/${encodeURIComponent(id)}`;
}

/** OpenStreetMap 에서 그 위치를 여는 주소(상세 화면의 "지도에서 보기") */
export function osmHref(lat: number, lng: number): string {
  return `https://www.openstreetmap.org/?mlat=${lat}&mlon=${lng}#map=17/${lat}/${lng}`;
}

/** 그 분야 카드 묶음 주소(문화생활 탭을 그 분야로 엶) */
export function genreHref(genre: FestivalGenre): string {
  return `/culture?genre=${genre}`;
}

export function pinStatus(festival: Pick<Festival, "months"> & { kind?: FestivalKind }, currentMonth: number): PinStatus {
  // 문화공간은 1 ~ 12월 모두 열려 "이번 달"로 셈하면 행사와 섞이므로 따로 색을 둡니다.
  if (festival.kind === "space") return "always";
  const left = monthsUntil(festival, currentMonth);
  if (left === 0) return "now";
  if (left === 1) return "soon";
  return "later";
}

// 지도에서 겹칠 때 이번 달 핀이 맨 위에 오도록 always(문화공간) → later → soon → now 순으로 그립니다.
const DRAW_ORDER: Record<PinStatus, number> = { always: 0, later: 1, soon: 2, now: 3 };
const BEST: PinStatus[] = ["now", "soon", "later"];

// 전시 · 공연은 한 건물(제주문예회관 등)에서 수십 건이 열려 핀이 한 점에 겹칩니다.
// 그래서 같은 좌표의 전시 · 공연을 "공연장 핀" 하나로 묶고, 말풍선에 분야별 개수를 보여 줍니다.
const VENUE_KINDS: FestivalKind[] = ["exhibition", "performance"];

function singlePin(f: Festival, status: PinStatus): FestivalPin {
  return {
    id: f.id,
    name: f.name,
    place: f.place,
    lat: f.lat,
    lng: f.lng,
    period: periodLabel(f),
    label: f.kind === "popup" ? "기간 한정 팝업" : f.kind === "space" ? "문화공간" : null,
    shape: isDated(f) ? "square" : "round",
    icon: f.icon,
    genre: f.genre,
    status,
    links: [
      { label: "자세히 보기", href: detailHref(f.id) },
      { label: `${genreLabel(f.genre)} 목록에서 보기`, href: genreHref(f.genre) },
    ],
  };
}

/**
 * 공연장 핀 이름: 행사 장소들의 앞부분 중 같은 낱말까지.
 * ["제주문예회관 대극장", "제주문예회관 제1전시실"] → "제주문예회관", ["문화공간 양", "문화공간 양"] → "문화공간 양"
 */
export function venueName(places: string[]): string {
  const words = places.map((p) => p.split(" "));
  const common: string[] = [];
  for (let i = 0; i < words[0].length && words.every((w) => w[i] === words[0][i]); i++) common.push(words[0][i]);
  return common.join(" ") || places[0];
}

/** 공연장 핀 색: 그곳 행사에 가장 많은 분야(같으면 먼저 나온 분야) */
export function mainGenre(genres: FestivalGenre[]): FestivalGenre {
  const counts = new Map<FestivalGenre, number>();
  for (const g of genres) counts.set(g, (counts.get(g) ?? 0) + 1);
  return [...counts.entries()].reduce((best, cur) => (cur[1] > best[1] ? cur : best))[0];
}

function venuePin(items: { f: Festival; status: PinStatus }[]): FestivalPin {
  const first = items[0].f;
  const count = (kind: FestivalKind) => items.filter(({ f }) => f.kind === kind).length;
  const kinds = VENUE_KINDS.filter((k) => count(k) > 0);
  return {
    id: `venue-${first.lat}-${first.lng}`,
    name: venueName(items.map(({ f }) => f.place)),
    place: first.region,
    lat: first.lat,
    lng: first.lng,
    period: kinds.map((k) => `${kindLabel(k)} ${count(k)}`).join(" · "),
    label: "전시 · 공연장",
    shape: "square",
    icon: count("performance") > 0 ? "theater" : "palette",
    genre: mainGenre(items.map(({ f }) => f.genre)),
    status: BEST.find((s) => items.some((i) => i.status === s)) ?? "later",
    // 같은 공연장의 전시 중 일부는 「전통·역사」 등 다른 칸에 있어 개수는 적지 않고 칸 목록으로만 보냅니다.
    links: kinds.map((k) => ({ label: `${genreLabel(KIND_GENRE[k])} 목록에서 보기`, href: genreHref(KIND_GENRE[k]) })),
  };
}

/**
 * 문화생활 목록 → 지도 핀 목록(시기 표시 포함). 끝난 팝업 · 전시 · 공연은 뺍니다.
 * today 가 null 이면(아직 모름) 모두 "later" 로 그리고 끝난 것도 가리지 않습니다.
 */
export function festivalPins(festivals: Festival[], today: string | null): FestivalPin[] {
  const pins: FestivalPin[] = [];
  const venues = new Map<string, { f: Festival; status: PinStatus }[]>();
  for (const f of festivals) {
    if (today !== null && isEnded(f, today)) continue;
    if (!isShownNow(f, today)) continue; // 먼 스포츠 일정은 지도에도 안 올림
    const status = today === null ? ("later" as const) : pinStatus(f, monthOf(today));
    if (VENUE_KINDS.includes(f.kind)) {
      const key = `${f.lat},${f.lng}`;
      venues.set(key, [...(venues.get(key) ?? []), { f, status }]);
    } else {
      pins.push(singlePin(f, status));
    }
  }
  for (const items of venues.values()) pins.push(venuePin(items));
  return pins.sort((a, b) => DRAW_ORDER[a.status] - DRAW_ORDER[b.status]);
}

/** 시기별 개수(범례에 씀) */
export function countByStatus(pins: FestivalPin[]): Record<PinStatus, number> {
  const counts: Record<PinStatus, number> = { now: 0, soon: 0, later: 0, always: 0 };
  for (const pin of pins) counts[pin.status] += 1;
  return counts;
}
