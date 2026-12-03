// 서버(api)를 부르는 곳은 이 파일 하나입니다. 화면 · 훅은 fetch 를 직접 부르지 않고 여기 함수만 씁니다.
// 서버 주소와 응답 모양은 docs/api.md 를 따릅니다.
import { KIND_GENRE, type Festival, type FestivalGenre, type FestivalIcon, type FestivalKind, type FestivalTag, type PopupDates } from "./festivals";
import type { Weather } from "./weather";

/** 서버 주소. web/.env.local 의 NEXT_PUBLIC_API_URL (로컬은 http://localhost:8000) */
export const API_URL = (process.env.NEXT_PUBLIC_API_URL ?? "http://localhost:8000").replace(/\/$/, "");

/** 서버가 주는 축제 한 곳의 모양 (docs/api.md 의 Festival) */
export type ApiFestival = {
  id: string;
  kind: FestivalKind;
  genre?: FestivalGenre; // 예전 서버에는 없음 → kind 로 정함
  icon: FestivalIcon;
  name: string;
  region: Festival["region"];
  place: string;
  lat: number;
  lng: number;
  months: number[];
  dates: PopupDates | null;
  last_held: PopupDates | null;
  homepage: string | null;
  summary: string;
  highlights: string[];
  tags: FestivalTag[];
  source: string;
  indoor?: boolean | null;
  image: { src: string; alt: string; license: string; page: string | null } | null;
};

/** 서버 모양(snake_case, 없으면 null) → 화면 모양(camelCase, 없으면 칸 없음). */
export function toFestival(api: ApiFestival): Festival {
  return {
    id: api.id,
    kind: api.kind,
    genre: api.genre ?? KIND_GENRE[api.kind],
    icon: api.icon,
    name: api.name,
    region: api.region,
    place: api.place,
    lat: api.lat,
    lng: api.lng,
    months: api.months,
    ...(api.dates && { dates: api.dates }),
    ...(api.last_held && { lastHeld: api.last_held }),
    ...(api.homepage && { homepage: api.homepage }),
    summary: api.summary,
    highlights: api.highlights,
    tags: api.tags,
    indoor: api.indoor ?? null,
    ...(api.image && {
      image: { src: api.image.src, alt: api.image.alt, license: api.image.license, ...(api.image.page && { page: api.image.page }) },
    }),
  };
}

/** GET /festivals — 서버가 꺼져 있거나 오류면 Error 를 던집니다(훅이 받아서 오류 화면을 그림). */
export async function fetchFestivals(signal?: AbortSignal): Promise<Festival[]> {
  const response = await fetch(`${API_URL}/festivals`, { signal });
  if (!response.ok) throw new Error(`서버 응답 ${response.status}`);
  const body: { items: ApiFestival[] } = await response.json();
  return body.items.map(toFestival);
}

// ---------------------------------------------------------------- 상세 · AI 꿀팁 (docs/api.md)

export type InfoItem = { label: string; value: string };
export type VenueGuide = { name: string; address: string; notes: string[]; page: string };

/** GET /festivals/{id} — 목록의 한 곳 + 공식 정보 표 · 데이터 꿀팁 · 장소 안내 */
export type FestivalDetail = Festival & { info: InfoItem[]; tips: string[]; venue: VenueGuide | null };

/** GET /festivals/{id}/ai-tips — AI 가 공식 정보만으로 만든 참고용 팁(방문 후기가 아님) */
export type AiTips = { tips: string[]; status: "ok" | "cached" | "unavailable"; model: string };

/** 없는 행사(404)를 다른 오류와 구분하려고 따로 둡니다. */
export class NotFoundError extends Error {}

export async function fetchFestivalDetail(id: string, signal?: AbortSignal): Promise<FestivalDetail> {
  const response = await fetch(`${API_URL}/festivals/${encodeURIComponent(id)}`, { signal });
  if (response.status === 404) throw new NotFoundError(id);
  if (!response.ok) throw new Error(`서버 응답 ${response.status}`);
  const body: ApiFestival & { info: InfoItem[]; tips: string[]; venue: VenueGuide | null } = await response.json();
  return { ...toFestival(body), info: body.info, tips: body.tips, venue: body.venue };
}

export async function fetchAiTips(id: string, signal?: AbortSignal): Promise<AiTips> {
  const response = await fetch(`${API_URL}/festivals/${encodeURIComponent(id)}/ai-tips`, { signal });
  if (!response.ok) throw new Error(`서버 응답 ${response.status}`);
  return response.json();
}

/** GET /weather — 제주시 · 서귀포시 오늘부터 4일 날씨. 날씨 서비스가 멈추면 Error(화면은 날씨 안내만 빼고 그대로). */
export async function fetchWeather(signal?: AbortSignal): Promise<Weather> {
  const response = await fetch(`${API_URL}/weather`, { signal });
  if (!response.ok) throw new Error(`서버 응답 ${response.status}`);
  return response.json();
}

// ---------------------------------------------------------------- 특별한 제주 (docs/api.md 의 LocalPlace)

/** 특별한 제주의 여섯 칸. 칩 순서도 이 순서입니다(날마다 달라지는 오일장을 맨 앞에). */
export const LOCAL_SECTIONS = ["market", "oreum", "beach", "olle", "food", "myth"] as const;
export type LocalSection = (typeof LOCAL_SECTIONS)[number];
export type LocalIcon = "store" | "mountain" | "waves" | "footprints" | "soup" | "landmark";

/** 늘 그 자리에 있는 제주다운 곳 한 곳. 칸에 해당하지 않는 필드는 null 입니다. */
export type LocalPlace = {
  id: string;
  section: LocalSection;
  icon: LocalIcon;
  name: string;
  region: string;
  address: string;
  lat: number;
  lng: number;
  summary: string;
  tags: string[];
  info: InfoItem[];
  homepage: string | null;
  source: string;
  market_days: number[] | null;
  next_market_day: string | null;
  course: { number: string; distance_km: number; hours: string; start: string; end: string; island: boolean } | null;
  oreum: { relative_m: number; altitude_m: number; effort: string; parking: boolean | null; toilet: boolean | null } | null;
  beach: { sand_m: number; shower: boolean; parking: number; visitors_last_year: number; crowd: string } | null;
  menus: string[] | null;
};

/** GET /local — 특별한 제주 전체(section 을 주면 그 칸만). 서버가 꺼져 있으면 Error. */
export async function getLocalPlaces(section?: LocalSection, signal?: AbortSignal): Promise<LocalPlace[]> {
  const query = section ? `?section=${section}` : "";
  const response = await fetch(`${API_URL}/local${query}`, { signal });
  if (!response.ok) throw new Error(`서버 응답 ${response.status}`);
  const body: { items: LocalPlace[] } = await response.json();
  return body.items;
}

/** GET /local/{id} — 한 곳. 없으면 NotFoundError(상세 화면이 "없어요"를 그림). */
export async function getLocalPlace(id: string, signal?: AbortSignal): Promise<LocalPlace> {
  const response = await fetch(`${API_URL}/local/${encodeURIComponent(id)}`, { signal });
  if (response.status === 404) throw new NotFoundError(id);
  if (!response.ok) throw new Error(`서버 응답 ${response.status}`);
  return response.json();
}
