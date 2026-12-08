// 서버(api)를 부르는 곳은 이 파일 하나입니다. 화면 · 훅은 fetch 를 직접 부르지 않고 여기 함수만 씁니다.
// 서버 주소와 응답 모양은 docs/api.md 를 따릅니다.
import { KIND_GENRE, type Festival, type FestivalGenre, type FestivalIcon, type FestivalKind, type FestivalTag, type PopupDates } from "./festivals";
import { pageQuery, type Page, type PageCursor } from "./paging";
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

/** GET /festivals/all — 전체 한꺼번에(지도 · 칸마다 개수 · 나만의 리스트). 서버가 꺼져 있거나 오류면 Error 를 던집니다. */
export async function fetchFestivals(signal?: AbortSignal): Promise<Festival[]> {
  const response = await fetch(`${API_URL}/festivals/all`, { signal });
  if (!response.ok) throw new Error(`서버 응답 ${response.status}`);
  const body: { items: ApiFestival[] } = await response.json();
  return body.items.map(toFestival);
}

/** 한 묶음의 개수(docs/api.md 「목록을 나눠 받기」, 서버는 1~50) */
export const PAGE_SIZE = 20;

/** GET /festivals 의 조건. 끝난 것 빼기 · 곧 열리는 순 정렬은 서버가 오늘(한국 날짜)로 합니다. */
export type FestivalQuery = {
  genre?: FestivalGenre | null;
  tag?: FestivalTag | null;
  region?: "제주시" | "서귀포시" | null;
  q?: string;
  month?: number | null;
  when?: string | null;
  indoor?: boolean;
  /** 상태 칩: 진행 중 · 곧 시작 · 지난(없으면 진행 중 + 곧 시작) */
  status?: FestivalStatus | null;
};

/** GET /festivals 의 status 값(docs/api.md) */
export type FestivalStatus = "now" | "soon" | "past";

/** 같은 조건에서 칩마다 몇 곳인지(status 만 빼고 셈) */
export type StatusCounts = Record<FestivalStatus, number>;

/** GET /festivals 한 묶음 + 칩 개수 */
export type FestivalPage = Page<Festival> & { counts: StatusCounts };

/** 조건을 주소 뒤쪽 글자로(cursor · size 없이). 같은 조건이면 같은 글자라 목록의 key 로 씁니다. */
export function festivalQueryKey(query: FestivalQuery): string {
  return pageQuery({ ...query });
}

/** GET /festivals — 한 묶음. 처음엔 cursor 를 null 로, 다음엔 받은 next_cursor 를 그대로 넣습니다. */
export async function fetchFestivalPage(query: FestivalQuery, cursor: PageCursor | null, signal?: AbortSignal): Promise<FestivalPage> {
  const response = await fetch(`${API_URL}/festivals${pageQuery({ ...query }, cursor, PAGE_SIZE)}`, { signal });
  if (!response.ok) throw new Error(`서버 응답 ${response.status}`);
  const body: Page<ApiFestival> & { counts: StatusCounts } = await response.json();
  return { ...body, items: body.items.map(toFestival) };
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

/** GET /local/all — 특별한 제주 전체 한꺼번에(칸마다 개수 · 오늘 서는 장 · 나만의 리스트). 서버가 꺼져 있으면 Error. */
export async function getLocalPlaces(signal?: AbortSignal): Promise<LocalPlace[]> {
  const response = await fetch(`${API_URL}/local/all`, { signal });
  if (!response.ok) throw new Error(`서버 응답 ${response.status}`);
  const body: { items: LocalPlace[] } = await response.json();
  return body.items;
}

/** GET /local 의 조건: 칸 · 칸 안의 거르개(lib/localPlaces.ts 의 SECTION_FILTERS key) · 검색어 */
export type LocalQuery = { section: LocalSection; filter?: string | null; q?: string };

export function localQueryKey(query: LocalQuery): string {
  return pageQuery({ ...query });
}

/** GET /local — 한 묶음. 처음엔 cursor 를 null 로, 다음엔 받은 next_cursor 를 그대로 넣습니다. */
export async function fetchLocalPage(query: LocalQuery, cursor: PageCursor | null, signal?: AbortSignal): Promise<Page<LocalPlace>> {
  const response = await fetch(`${API_URL}/local${pageQuery({ ...query }, cursor, PAGE_SIZE)}`, { signal });
  if (!response.ok) throw new Error(`서버 응답 ${response.status}`);
  return response.json();
}

/** GET /local/{id} — 한 곳. 없으면 NotFoundError(상세 화면이 "없어요"를 그림). */
export async function getLocalPlace(id: string, signal?: AbortSignal): Promise<LocalPlace> {
  const response = await fetch(`${API_URL}/local/${encodeURIComponent(id)}`, { signal });
  if (response.status === 404) throw new NotFoundError(id);
  if (!response.ok) throw new Error(`서버 응답 ${response.status}`);
  return response.json();
}

// ---------------------------------------------------------------- 도움말 AI 자유 질문 (docs/api.md 의 /help/ask · /help/usage)

/** POST /help/ask 의 답. ok 일 때만 answer 가 있고, free_left 는 이 요청 뒤 오늘 남은 무료 횟수. */
export type HelpAskStatus = "ok" | "limit" | "bad_key" | "unavailable";
export type HelpAskResult = { answer: string; status: HelpAskStatus; free_left: number };
export type HelpUsage = { free_limit: number; free_left: number };

/** 로그인 토큰이 없거나 낡았을 때(401). 화면은 다시 로그인을 안내합니다. */
export class UnauthorizedError extends Error {}

function helpHeaders(token: string, ownKey?: string | null): HeadersInit {
  // 본인 키는 이 요청의 헤더로만 보냅니다. 서버는 저장하지 않습니다.
  return {
    Authorization: `Bearer ${token}`,
    "Content-Type": "application/json",
    ...(ownKey && { "X-Gemini-Key": ownKey }),
  };
}

/** POST /help/ask — 401 이면 UnauthorizedError, 그 밖의 오류 · 서버 꺼짐은 Error. */
export async function askHelp(question: string, token: string, ownKey?: string | null, signal?: AbortSignal): Promise<HelpAskResult> {
  const response = await fetch(`${API_URL}/help/ask`, {
    method: "POST",
    headers: helpHeaders(token, ownKey),
    body: JSON.stringify({ question }),
    signal,
  });
  if (response.status === 401) throw new UnauthorizedError("401");
  if (!response.ok) throw new Error(`서버 응답 ${response.status}`);
  return response.json();
}

/** GET /help/usage — 오늘 남은 무료 횟수. 401 이면 UnauthorizedError. */
export async function fetchHelpUsage(token: string, signal?: AbortSignal): Promise<HelpUsage> {
  const response = await fetch(`${API_URL}/help/usage`, { headers: helpHeaders(token), signal });
  if (response.status === 401) throw new UnauthorizedError("401");
  if (!response.ok) throw new Error(`서버 응답 ${response.status}`);
  return response.json();
}

// ---------------------------------------------------------------- 방문 후기 (docs/api.md 의 「후기」)

/** 후기를 다는 곳: 문화생활(festival) · 특별한 제주(local) */
export type ReviewKind = "festival" | "local";

/** 후기 한 개. author 는 이메일 앞 두 글자 + ** 라 이메일은 오지 않습니다. */
export type Review = {
  id: number;
  kind: ReviewKind;
  place_id: string;
  body: string;
  emotion: string | null;
  tags: string[];
  author: string;
  mine: boolean;
  created_at: string;
  edited: boolean;
};

export type ReviewEmotion = { key: string; emoji: string; label: string };
export type ReviewTag = { word: string; meaning: string };
/** GET /reviews/options — 감정 · 태그 목록은 서버 한 곳에서만 정합니다(화면에 따로 적지 않음). */
export type ReviewOptions = { emotions: ReviewEmotion[]; tags: ReviewTag[]; max_length: number; max_tags: number };
/** GET /reviews — 한 묶음 + 그곳 후기 전체로 센 수(total · 감정 · 태그). 로그인했으면 내 글이 맨 앞 */
export type ReviewList = Page<Review> & { emotions: Record<string, number>; tags: Record<string, number> };
/** 쓰기 · 고치기 요청 본문 */
export type ReviewInput = { body: string; emotion: string | null; tags: string[] };

/** 서버가 거절한 쓰기(400 금칙어 · 내 글 신고, 404, 409 이미 씀, 422 길이). status 로 문구를 고릅니다. */
export class ReviewError extends Error {
  readonly status: number;
  readonly detail: string | null;
  constructor(status: number, detail: string | null) {
    super(`서버 응답 ${status}`);
    this.status = status;
    this.detail = detail;
  }
}

function reviewHeaders(token: string | null): HeadersInit {
  return { "Content-Type": "application/json", ...(token && { Authorization: `Bearer ${token}` }) };
}

/** 401 은 UnauthorizedError, 그 밖의 거절은 ReviewError(서버의 detail 글과 함께). 서버가 꺼져 있으면 fetch 가 던진 Error 그대로. */
async function reviewFailure(response: Response): Promise<never> {
  if (response.status === 401) throw new UnauthorizedError("401");
  const body: unknown = await response.json().catch(() => null);
  const detail = typeof body === "object" && body !== null && typeof (body as { detail?: unknown }).detail === "string" ? (body as { detail: string }).detail : null;
  throw new ReviewError(response.status, detail);
}

export async function fetchReviewOptions(signal?: AbortSignal): Promise<ReviewOptions> {
  const response = await fetch(`${API_URL}/reviews/options`, { signal });
  if (!response.ok) throw new Error(`서버 응답 ${response.status}`);
  return response.json();
}

/** GET /reviews — 토큰을 보내면 내 글에 mine 이 채워집니다(보기는 로그인 없이도 됨). 처음엔 cursor 없이, 다음엔 받은 next_cursor 그대로. */
export async function fetchReviews(
  kind: ReviewKind,
  placeId: string,
  token: string | null,
  signal?: AbortSignal,
  cursor: PageCursor | null = null,
): Promise<ReviewList> {
  const query = pageQuery({ kind, place_id: placeId }, cursor, PAGE_SIZE);
  const response = await fetch(`${API_URL}/reviews${query}`, { headers: reviewHeaders(token), signal });
  if (!response.ok) throw new Error(`서버 응답 ${response.status}`);
  return response.json();
}

export async function createReview(kind: ReviewKind, placeId: string, input: ReviewInput, token: string): Promise<Review> {
  const response = await fetch(`${API_URL}/reviews`, {
    method: "POST",
    headers: reviewHeaders(token),
    body: JSON.stringify({ kind, place_id: placeId, ...input }),
  });
  if (!response.ok) return reviewFailure(response);
  return response.json();
}

export async function updateReview(id: number, input: ReviewInput, token: string): Promise<Review> {
  const response = await fetch(`${API_URL}/reviews/${id}`, { method: "PATCH", headers: reviewHeaders(token), body: JSON.stringify(input) });
  if (!response.ok) return reviewFailure(response);
  return response.json();
}

export async function deleteReview(id: number, token: string): Promise<void> {
  const response = await fetch(`${API_URL}/reviews/${id}`, { method: "DELETE", headers: reviewHeaders(token) });
  if (!response.ok) return reviewFailure(response);
}

/** POST /reviews/{id}/report — 서로 다른 3명이 신고하면 hidden: true(목록에서 빠짐) */
export async function reportReview(id: number, token: string): Promise<{ hidden: boolean }> {
  const response = await fetch(`${API_URL}/reviews/${id}/report`, { method: "POST", headers: reviewHeaders(token) });
  if (!response.ok) return reviewFailure(response);
  return response.json();
}

// ---------------------------------------------------------------- 관리자 (docs/api.md 의 「관리자 주소」)
// 관리자인지는 서버가 정합니다(ADMIN_EMAILS). 화면은 서버가 403 을 주면 「관리자만」 안내를 보일 뿐입니다.

export type AdminUser = { id: string; email: string | null; suspended: boolean; created_at: string; review_count: number };

/** 문화생활 한 곳(DB 한 줄 모양). start_date · end_date 는 "2026-05-01" 글자, 문화공간(space)은 null */
export type AdminFestival = {
  id: string;
  kind: string;
  icon: string;
  name: string;
  region: string;
  place: string;
  lat: number;
  lng: number;
  start_date: string | null;
  end_date: string | null;
  homepage: string | null;
  summary: string;
  highlights: string[];
  tags: string[];
  indoor: boolean | null;
  source: string;
  hidden: boolean;
};

/** 특별한 제주 한 곳(DB 한 줄 모양). 칸마다 다른 값(extra)은 관리자 화면에서 다루지 않습니다. */
export type AdminLocalPlace = {
  id: string;
  section: string;
  icon: string;
  name: string;
  region: string;
  address: string;
  lat: number;
  lng: number;
  summary: string;
  tags: string[];
  homepage: string | null;
  sort_key: number;
  source: string;
  hidden: boolean;
};

export type AdminReview = {
  id: number;
  kind: ReviewKind;
  place_id: string;
  place_name: string;
  body: string;
  emotion: string | null;
  tags: string[];
  author: string;
  user_email: string | null;
  hidden: boolean;
  report_count: number;
  created_at: string;
};

/** 나눠 받은 한 묶음. next_cursor 를 다음 cursor 로 보내면 다음 묶음, null 이면 끝 */
export type AdminPage<T> = { items: T[]; next_cursor: number | null; total: number };

/** 목록 조건. hidden: "" = 전부, "true" = 숨긴 것만, "false" = 보이는 것만 */
export type AdminQuery = { q?: string; hidden?: "" | "true" | "false"; cursor?: number; size?: number };

/** 관리자 주소의 거절(401 · 403 · 404 · 422 …). detail 은 서버가 준 안내 문구(화면에 그대로 보임) */
export class AdminError extends Error {
  readonly status: number;
  readonly detail: string | null;
  constructor(status: number, detail: string | null) {
    super(`서버 응답 ${status}`);
    this.status = status;
    this.detail = detail;
  }
}

/** 관리자 주소 공통: 토큰을 붙이고, 실패하면 AdminError(서버의 detail 과 함께). 서버가 꺼져 있으면 fetch 의 Error 그대로. */
async function adminFetch<T>(path: string, token: string, init?: { method?: string; body?: unknown; signal?: AbortSignal }): Promise<T> {
  const response = await fetch(`${API_URL}/admin${path}`, {
    method: init?.method ?? "GET",
    headers: { "Content-Type": "application/json", Authorization: `Bearer ${token}` },
    ...(init?.body !== undefined && { body: JSON.stringify(init.body) }),
    signal: init?.signal,
  });
  if (!response.ok) {
    const body: unknown = await response.json().catch(() => null);
    const detail = typeof body === "object" && body !== null && typeof (body as { detail?: unknown }).detail === "string" ? (body as { detail: string }).detail : null;
    throw new AdminError(response.status, detail);
  }
  return response.json();
}

/** 목록 조건 → 쿼리 글자. 빈 값은 보내지 않습니다. */
export function adminQueryString({ q, hidden, cursor, size }: AdminQuery): string {
  const params = new URLSearchParams();
  if (q?.trim()) params.set("q", q.trim());
  if (hidden) params.set("hidden", hidden);
  if (cursor) params.set("cursor", String(cursor));
  if (size) params.set("size", String(size));
  const text = params.toString();
  return text ? `?${text}` : "";
}

/** 관리자 목록의 세 갈래 + 사용자. 주소 이름이 곧 탭 이름입니다. */
export type AdminResource = "users" | "festivals" | "local" | "reviews";

export function adminWhoami(token: string, signal?: AbortSignal): Promise<{ email: string | null }> {
  return adminFetch("/whoami", token, { signal });
}

export function adminList<T>(resource: AdminResource, query: AdminQuery, token: string, signal?: AbortSignal): Promise<AdminPage<T>> {
  return adminFetch(`/${resource}${adminQueryString(query)}`, token, { signal });
}

/** 보낸 칸만 고칩니다. 숨김 · 다시 보이기는 { hidden }, 정지 · 해제는 { suspended } */
export function adminPatch<T>(resource: AdminResource, id: string | number, changes: Record<string, unknown>, token: string): Promise<T> {
  return adminFetch(`/${resource}/${encodeURIComponent(String(id))}`, token, { method: "PATCH", body: changes });
}

export function adminCreate<T>(resource: "festivals" | "local", body: Record<string, unknown>, token: string): Promise<T> {
  return adminFetch(`/${resource}`, token, { method: "POST", body });
}

// ---------------------------------------------------------------- 관리자 AI 입력 (docs/api.md 「AI 에 시키기」)

export type AdminAiOp = "add" | "update" | "hide" | "show";
/** 미리보기 한 줄. error 가 있으면 적용할 수 없습니다. check 는 AI 가 채워 사람이 확인해야 할 칸. */
export type AdminAiAction = {
  op: AdminAiOp;
  resource: "festivals" | "local";
  id: string | null;
  name: string;
  fields: Record<string, unknown>;
  before: Record<string, unknown> | null;
  check: string[];
  error: string | null;
  reason: string;
};
export type AdminAiPlan = { status: "ok" | "empty" | "unavailable"; summary: string; actions: AdminAiAction[] };
export type AdminAiResult = { ok: boolean; op: AdminAiOp; resource: "festivals" | "local"; id: string | null; name: string; error: string | null };

/** 말 → 바꿀 목록(미리보기). DB 는 바뀌지 않습니다. */
export function adminAiPlan(command: string, token: string, signal?: AbortSignal): Promise<AdminAiPlan> {
  return adminFetch("/ai/plan", token, { method: "POST", body: { command }, signal });
}

/** 고른 줄만 적용. 서버가 줄마다 다시 검사하고, 실패한 줄이 있어도 나머지는 적용합니다. */
export function adminAiApply(
  actions: Pick<AdminAiAction, "op" | "resource" | "id" | "fields">[],
  token: string,
): Promise<{ results: AdminAiResult[] }> {
  return adminFetch("/ai/apply", token, { method: "POST", body: { actions } });
}
