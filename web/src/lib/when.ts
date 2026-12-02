// "언제 갈까" 계산: 오늘 · 이번 주말 · 고른 날짜에 열리는지. 날짜는 모두 "2026-12-05" 글자(한국 날짜)입니다.
import type { Festival } from "./festivals";

/** 언제: "today" · "weekend" · "2026-12-05"(고른 날짜). null 이면 언제든 */
export type When = string | null;

const toUtc = (day: string) => Date.UTC(Number(day.slice(0, 4)), Number(day.slice(5, 7)) - 1, Number(day.slice(8, 10)));
const fromUtc = (ms: number) => new Date(ms).toISOString().slice(0, 10);

export function addDays(day: string, n: number): string {
  return fromUtc(toUtc(day) + n * 86_400_000);
}

/** 0 = 일요일 … 6 = 토요일 */
export function weekday(day: string): number {
  return new Date(toUtc(day)).getUTCDay();
}

/** 이번 주말: 토요일이면 [토, 일], 일요일이면 [일], 평일이면 다가오는 [토, 일] */
export function weekendDays(today: string): string[] {
  const w = weekday(today);
  if (w === 0) return [today];
  const saturday = addDays(today, 6 - w);
  return [saturday, addDays(saturday, 1)];
}

/** 주소의 ?when= 값 → When (모르는 값은 null) */
export function parseWhen(value: string | null | undefined): When {
  if (value === "today" || value === "weekend") return value;
  return value && /^\d{4}-\d{2}-\d{2}$/.test(value) ? value : null;
}

/** When → 확인할 날짜들. 오늘을 아직 모르면(서버에서 그리는 중) null */
export function daysFor(when: When, today: string | null): string[] | null {
  if (when === null) return null;
  if (when === "today") return today ? [today] : null;
  if (when === "weekend") return today ? weekendDays(today) : null;
  return [when];
}

const DAY_NAMES = ["일", "월", "화", "수", "목", "금", "토"];

/** "2026-12-05" → "12.5(토)" */
export function shortDay(day: string): string {
  return `${Number(day.slice(5, 7))}.${Number(day.slice(8, 10))}(${DAY_NAMES[weekday(day)]})`;
}

/** 목록 제목 앞에 붙일 말: "오늘" · "이번 주말 12.5(토) ~ 12.6(일)" · "12.9(수)" */
export function whenLabel(when: When, today: string | null): string | null {
  const days = daysFor(when, today);
  if (!days) return null;
  const range = days.length === 1 ? shortDay(days[0]) : `${shortDay(days[0])} ~ ${shortDay(days[days.length - 1])}`;
  if (when === "today") return `오늘 ${range}`;
  if (when === "weekend") return `이번 주말 ${range}`;
  return range;
}

/**
 * 그날 열리는지.
 * 팝업 · 전시 · 공연: 기간(dates) 안이면.
 * 축제: 해마다 열리므로 공공데이터의 개최 기간(lastHeld)을 같은 해로 옮겨 "월-일"로 비교합니다(예상).
 */
export function isOnDay(festival: Pick<Festival, "dates" | "lastHeld"> & { kind?: Festival["kind"] }, day: string): boolean {
  if (festival.kind === "space") return true; // 문화공간은 늘 열려 있음(쉬는 날은 상세의 이용 안내로)
  if (festival.dates) return festival.dates.start <= day && day <= festival.dates.end;
  const held = festival.lastHeld;
  if (!held) return false;
  const md = day.slice(5);
  const [from, to] = [held.start.slice(5), held.end.slice(5)];
  return from <= to ? from <= md && md <= to : md >= from || md <= to; // 해를 넘기는 축제(12월 ~ 1월)
}
