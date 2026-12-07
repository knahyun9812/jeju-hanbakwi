// 관리자 화면의 계산(화면 없이 테스트합니다): 입력 칸 검사 · 요청 본문 만들기 · 목록 합치기 · 오류 문구.
// 검사 규칙은 서버(api/services/admin.py)와 같습니다. 화면에서 먼저 알려 주고, 서버가 다시 한 번 막습니다.
import { AdminError, UnauthorizedError, type AdminFestival, type AdminLocalPlace } from "./api";
import { ADMIN_TEXT } from "./brand";
import { KIND_LABELS } from "./festivals";

export type PlaceResource = "festivals" | "local";

export const REGIONS = ["제주시", "서귀포시"] as const;
export const JEJU_LAT = [33.0, 33.7] as const;
export const JEJU_LNG = [126.0, 127.0] as const;
/** 특별한 제주 칸 (순서 = 화면 순서) */
export const LOCAL_SECTION_KEYS = ["market", "oreum", "beach", "olle", "food", "myth"] as const;
/** 특별한 제주 그림 (lib/api.ts 의 LocalIcon) */
export const LOCAL_ICON_KEYS = ["store", "mountain", "waves", "footprints", "soup", "landmark"] as const;

/** 입력 칸의 값. 모두 글자로 두고, 보낼 때 숫자 · 목록으로 바꿉니다. */
export type PlaceForm = {
  type: string; // 문화생활은 kind, 특별한 제주는 section
  icon: string;
  name: string;
  region: string;
  where: string; // 문화생활은 place, 특별한 제주는 address
  lat: string;
  lng: string;
  startDate: string;
  endDate: string;
  homepage: string;
  summary: string;
  highlights: string;
  tags: string;
  indoor: "" | "true" | "false";
};

export function emptyForm(resource: PlaceResource): PlaceForm {
  return {
    type: resource === "festivals" ? "festival" : "market",
    icon: "store",
    name: "",
    region: "제주시",
    where: "",
    lat: "",
    lng: "",
    startDate: "",
    endDate: "",
    homepage: "",
    summary: "",
    highlights: "",
    tags: "",
    indoor: "",
  };
}

export function formFromRow(row: AdminFestival | AdminLocalPlace): PlaceForm {
  const festival = "kind" in row ? row : null;
  return {
    type: festival ? festival.kind : (row as AdminLocalPlace).section,
    icon: row.icon,
    name: row.name,
    region: row.region,
    where: festival ? festival.place : (row as AdminLocalPlace).address,
    lat: String(row.lat),
    lng: String(row.lng),
    startDate: festival?.start_date ?? "",
    endDate: festival?.end_date ?? "",
    homepage: row.homepage ?? "",
    summary: row.summary,
    highlights: festival ? festival.highlights.join(", ") : "",
    tags: row.tags.join(", "),
    indoor: festival?.indoor === true ? "true" : festival?.indoor === false ? "false" : "",
  };
}

/** 쉼표로 나눈 글 → 목록 (빈 것은 버림) */
export function splitList(text: string): string[] {
  return text.split(",").map((part) => part.trim()).filter(Boolean);
}

/** 입력 칸 검사. 문제가 있으면 화면에 보일 문구, 없으면 null. (서버와 같은 순서 · 같은 문구) */
export function checkPlaceForm(resource: PlaceResource, form: PlaceForm): string | null {
  const e = ADMIN_TEXT.errors;
  if (resource === "festivals" && !(form.type in KIND_NAMES)) return e.kind;
  if (resource === "local" && !(LOCAL_SECTION_KEYS as readonly string[]).includes(form.type)) return e.section;
  const name = form.name.trim();
  if (!name || name.length > 100) return e.name;
  const lat = Number(form.lat);
  const lng = Number(form.lng);
  const inJeju = form.lat.trim() !== "" && form.lng.trim() !== "" && lat >= JEJU_LAT[0] && lat <= JEJU_LAT[1] && lng >= JEJU_LNG[0] && lng <= JEJU_LNG[1];
  if (!inJeju) return e.coords;
  if (!(REGIONS as readonly string[]).includes(form.region)) return e.region;
  if (!form.icon.trim()) return e.icon;
  const homepage = form.homepage.trim();
  if (homepage && !/^https?:\/\//.test(homepage)) return e.homepage;
  if (resource === "festivals") {
    if (form.type !== "space" && (!form.startDate || !form.endDate)) return e.dates;
    if (form.startDate && form.endDate && form.endDate < form.startDate) return e.dateOrder;
  }
  return null;
}

/** 문화생활 kind → 이름 (lib/festivals.ts 의 KIND_LABELS 를 그대로 씀) */
export const KIND_NAMES: Record<string, string> = Object.fromEntries(KIND_LABELS.map(({ kind, label }) => [kind, label]));

/** 입력 칸 → 서버에 보낼 본문 (docs/api.md 의 AdminFestival · AdminLocalPlace 칸 이름) */
export function formToBody(resource: PlaceResource, form: PlaceForm): Record<string, unknown> {
  const common = {
    icon: form.icon.trim(),
    name: form.name.trim(),
    region: form.region,
    lat: Number(form.lat),
    lng: Number(form.lng),
    homepage: form.homepage.trim() || null,
    summary: form.summary.trim(),
    tags: splitList(form.tags),
  };
  if (resource === "local") return { section: form.type, address: form.where.trim(), ...common };
  return {
    kind: form.type,
    place: form.where.trim(),
    ...common,
    start_date: form.startDate || null,
    end_date: form.endDate || null,
    highlights: splitList(form.highlights),
    indoor: form.indoor === "" ? null : form.indoor === "true",
  };
}

/** 고치기: 원래 값과 달라진 칸만 보냅니다(서버는 보낸 칸만 고침). */
export function changedFields(before: Record<string, unknown>, after: Record<string, unknown>): Record<string, unknown> {
  const changes: Record<string, unknown> = {};
  for (const [key, value] of Object.entries(after)) {
    if (JSON.stringify(value) !== JSON.stringify(before[key])) changes[key] = value;
  }
  return changes;
}

/** 다음 묶음을 뒤에 붙입니다. 그사이 목록이 바뀌어 같은 것이 또 오면 한 번만 둡니다. */
export function appendPage<T extends { id: string | number }>(items: T[], more: T[]): T[] {
  const seen = new Set(items.map((item) => item.id));
  return [...items, ...more.filter((item) => !seen.has(item.id))];
}

/** 고친 한 줄을 목록 안에서 바꿔 끼웁니다(다시 불러오지 않고 바로 보이게). */
export function replaceItem<T extends { id: string | number }>(items: T[], updated: T): T[] {
  return items.map((item) => (item.id === updated.id ? updated : item));
}

/** 오류 → 화면 문구. 서버가 준 안내(detail)가 있으면 그대로, 꺼져 있으면 서버 문구. */
export function adminErrorText(error: unknown): string {
  if (error instanceof UnauthorizedError) return ADMIN_TEXT.sessionExpired;
  if (error instanceof AdminError) {
    if (error.status === 401) return ADMIN_TEXT.sessionExpired;
    if (error.status === 403) return error.detail ?? ADMIN_TEXT.forbidden;
    if (error.detail) return error.detail;
  }
  return ADMIN_TEXT.serverDown;
}

/** "2026-12-07T02:26:36+00:00" → "2026. 12. 7." (한국 날짜) */
export function shortDate(iso: string): string {
  const date = new Date(iso);
  if (Number.isNaN(date.getTime())) return iso.slice(0, 10);
  return date.toLocaleDateString("ko-KR", { timeZone: "Asia/Seoul" });
}
