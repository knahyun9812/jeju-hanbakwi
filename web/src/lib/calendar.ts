// 내 캘린더 계산: 달의 칸 만들기, 날짜별로 그날의 곳 모으기, 행사 기간 띠의 줄 나누기.
// 날짜는 모두 "2026-12-05" 글자(제주 날짜), 달은 "2026-12" 글자입니다. 화면 없이 테스트할 수 있게 순수 함수만 둡니다.
// 캘린더에 찍는 것 세 가지: 가고 싶은 곳에 담은 행사의 기간(띠) · 내가 정한 갈 날 · 다녀온 날.
import { addDays, weekday } from "./when";
import type { Plans } from "./plans";
import type { Visit } from "./visited";

/** 캘린더에 올릴 곳: 이름과(행사면) 기간 */
export type CalendarPlace = { id: string; name: string; dates?: { start: string; end: string } };

export type CalendarInput = {
  /** 이름을 찾을 곳들(담은 행사 + 특별한 제주) */
  places: CalendarPlace[];
  /** 가고 싶은 곳 id(하트 − 다녀온 곳). 기간 띠와 갈 날은 여기 있는 곳만 */
  wish: string[];
  plans: Plans;
  visits: Visit[];
};

/** 그날 칸에 보이는 것: 다녀온 날 · 갈 날 · 행사 기간 */
export type DayItemType = "visit" | "plan" | "period";
export type DayItem = { id: string; name: string; type: DayItemType };

/** "2026-12-05" → "2026-12" */
export function monthOf(day: string): string {
  return day.slice(0, 7);
}

/** 달 옮기기: ("2026-12", 1) → "2027-01" */
export function shiftMonth(month: string, n: number): string {
  const index = Number(month.slice(0, 4)) * 12 + Number(month.slice(5, 7)) - 1 + n;
  return `${Math.floor(index / 12)}-${String((index % 12) + 1).padStart(2, "0")}`;
}

/** 그 달의 날 수 */
function daysIn(month: string): number {
  const next = `${shiftMonth(month, 1)}-01`;
  return Number(addDays(next, -1).slice(8, 10));
}

/** 달의 칸: 일요일부터 시작하는 주(7칸)들. 그 달이 아닌 칸은 null */
export function monthGrid(month: string): (string | null)[][] {
  const first = `${month}-01`;
  const cells: (string | null)[] = Array(weekday(first)).fill(null);
  for (let d = 0; d < daysIn(month); d++) cells.push(addDays(first, d));
  while (cells.length % 7) cells.push(null);
  const weeks: (string | null)[][] = [];
  for (let i = 0; i < cells.length; i += 7) weeks.push(cells.slice(i, i + 7));
  return weeks;
}

/** 그날의 곳들: 다녀온 날 → 갈 날 → 행사 기간 순. 이름을 모르는 곳(끝나서 빠진 곳)은 뺍니다. */
export function dayItems(day: string, input: CalendarInput): DayItem[] {
  const byId = new Map(input.places.map((p) => [p.id, p]));
  const wish = new Set(input.wish);
  const items: DayItem[] = [];
  const add = (id: string, type: DayItemType) => {
    const place = byId.get(id);
    if (place) items.push({ id, name: place.name, type });
  };
  input.visits.filter((v) => v.date === day).forEach((v) => add(v.id, "visit"));
  input.wish.filter((id) => input.plans[id] === day).forEach((id) => add(id, "plan"));
  input.places
    .filter((p) => wish.has(p.id) && p.dates && p.dates.start <= day && day <= p.dates.end)
    .forEach((p) => add(p.id, "period"));
  return items;
}

/** 기간 띠 하나: 몇째 줄(lane)에 그릴지까지 */
export type PeriodBand = { id: string; name: string; start: string; end: string; lane: number };

/**
 * from ~ to(달력의 한 주)에 걸친 행사 기간 띠. 일찍 시작하는 것부터 비어 있는 가장 위 줄에 놓아
 * 여러 날에 걸친 띠가 칸마다 같은 높이로 이어지게 합니다.
 * 주마다 따로 나누는 까닭: 달 전체로 나누면 앞 주의 띠가 끝난 뒤에도 아래 줄에 밀린 띠가 "+n" 으로 숨어 버려서요.
 */
export function periodBands(from: string, to: string, input: CalendarInput): PeriodBand[] {
  const [first, last] = [from, to];
  const wish = new Set(input.wish);
  const periods = input.places
    .filter((p) => wish.has(p.id) && p.dates && p.dates.start <= last && first <= p.dates.end)
    .map((p) => ({ id: p.id, name: p.name, start: p.dates!.start, end: p.dates!.end }))
    .sort((a, b) => a.start.localeCompare(b.start) || a.end.localeCompare(b.end));
  const laneEnds: string[] = []; // 줄마다 마지막 띠가 끝나는 날
  return periods.map((p) => {
    let lane = laneEnds.findIndex((end) => end < p.start);
    if (lane === -1) lane = laneEnds.length;
    laneEnds[lane] = p.end;
    return { ...p, lane };
  });
}
