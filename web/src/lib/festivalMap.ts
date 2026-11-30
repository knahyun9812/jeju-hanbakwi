// 홈의 "제주 축제 · 팝업 지도"에 쓰는 계산. 지도 그리기(Leaflet)와 떼어 두어 화면 없이 테스트합니다.
import { isEnded, isPopup, monthOf, monthsUntil, periodLabel, type Festival, type FestivalIcon } from "./festivals";

/** 핀 색을 정하는 시기: 이번 달 · 다음 달 · 그 뒤 */
export type PinStatus = "now" | "soon" | "later";

export type FestivalPin = {
  id: string;
  name: string;
  place: string;
  lat: number;
  lng: number;
  period: string; // "3 ~ 4월" 또는 "12.5 ~ 12.25"
  popup: boolean; // 팝업은 핀 모양을 둥근 네모(간판)로 바꿉니다
  icon: FestivalIcon; // 핀 안에 그릴 픽토그램
  status: PinStatus;
};

/** 제주도 전체가 한 화면에 들어오는 범위(남서쪽 · 북동쪽). 가파도 · 성산까지 들어옵니다. */
export const JEJU_BOUNDS: [[number, number], [number, number]] = [
  [33.15, 126.15],
  [33.57, 126.97],
];

export function pinStatus(festival: Pick<Festival, "months">, currentMonth: number): PinStatus {
  const left = monthsUntil(festival, currentMonth);
  if (left === 0) return "now";
  if (left === 1) return "soon";
  return "later";
}

// 지도에서 겹칠 때 이번 달 핀이 맨 위에 오도록 later → soon → now 순으로 그립니다.
const DRAW_ORDER: Record<PinStatus, number> = { later: 0, soon: 1, now: 2 };

/**
 * 축제 · 팝업 목록 → 지도 핀 목록(시기 표시 포함). 끝난 팝업은 뺍니다.
 * today 가 null 이면(아직 모름) 모두 "later" 로 그리고 끝난 팝업도 가리지 않습니다.
 */
export function festivalPins(festivals: Festival[], today: string | null): FestivalPin[] {
  return festivals
    .filter((f) => today === null || !isEnded(f, today))
    .map((f) => ({
      id: f.id,
      name: f.name,
      place: f.place,
      lat: f.lat,
      lng: f.lng,
      period: periodLabel(f),
      popup: isPopup(f),
      icon: f.icon,
      status: today === null ? ("later" as const) : pinStatus(f, monthOf(today)),
    }))
    .sort((a, b) => DRAW_ORDER[a.status] - DRAW_ORDER[b.status]);
}

/** 시기별 개수(범례에 씀) */
export function countByStatus(pins: FestivalPin[]): Record<PinStatus, number> {
  const counts: Record<PinStatus, number> = { now: 0, soon: 0, later: 0 };
  for (const pin of pins) counts[pin.status] += 1;
  return counts;
}
