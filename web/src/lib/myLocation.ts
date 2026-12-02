// 홈 지도를 "내 위치 주변"으로 시작할지, "제주 전체"로 시작할지 정하는 계산. 화면 없이 테스트하려고 떼어 둡니다.
import { LOCATION_TEXT } from "./brand";
import { JEJU_BOUNDS } from "./festivalMap";

/** 브라우저에서 위치를 얻은 결과 */
export type LocationResult =
  | { status: "found"; lat: number; lng: number }
  | { status: "denied" } // 위치 권한을 거절함
  | { status: "unavailable" }; // 위치 기능이 없거나, 못 찾았거나, 시간이 너무 걸림

/** 내 위치 주변을 볼 때의 확대 단계. 동네 몇 곳이 한 화면에 들어오고, 핀이 서로 덜 겹칩니다. */
export const NEAR_ZOOM = 12;

/** 지도 첫 화면 */
export type StartView =
  | { kind: "near"; lat: number; lng: number; zoom: number }
  | { kind: "all"; reason: "loading" | "outside" | "denied" | "unavailable" };

/** 점이 제주도(우도 · 마라도 포함) 안인지. 지도에 들어오는 범위(JEJU_BOUNDS)로 봅니다. */
export function isInJeju(lat: number, lng: number): boolean {
  const [[south, west], [north, east]] = JEJU_BOUNDS;
  return lat >= south && lat <= north && lng >= west && lng <= east;
}

/**
 * 위치 결과 → 첫 화면.
 * 제주 안이면 내 위치를 가운데로 확대하고, 제주 밖(여행 전 집에서 보는 경우)이나 위치를 모르면 제주 전체를 보여 줍니다.
 * null 은 아직 묻는 중 — 그동안은 제주 전체.
 */
export function startView(location: LocationResult | null): StartView {
  if (location === null) return { kind: "all", reason: "loading" };
  if (location.status !== "found") return { kind: "all", reason: location.status };
  if (!isInJeju(location.lat, location.lng)) return { kind: "all", reason: "outside" };
  return { kind: "near", lat: location.lat, lng: location.lng, zoom: NEAR_ZOOM };
}

/** 지도 위에 한 줄로 알려 줄 말(제주 전체를 보여 주는 이유). 알릴 것이 없으면 null */
export function startViewMessage(view: StartView): string | null {
  if (view.kind === "near") return LOCATION_TEXT.near;
  return view.reason === "loading" ? null : LOCATION_TEXT[view.reason];
}
