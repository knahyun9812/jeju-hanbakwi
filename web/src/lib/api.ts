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
