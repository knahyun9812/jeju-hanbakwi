// 날짜가 정해진 행사(팝업 · 전시 · 공연)의 "지금 열림 · 곧 열림" 계산. lib/culture.ts 가 분야별로 나눠 씁니다.
import { isOpenToday, isDated, type Festival } from "./festivals";

/** "2026-11-30" → "2026-12-01" 까지 며칠(1). 두 날짜 모두 "연-월-일" 글자입니다. */
export function daysBetween(from: string, to: string): number {
  const toUtc = (d: string) => Date.UTC(Number(d.slice(0, 4)), Number(d.slice(5, 7)) - 1, Number(d.slice(8, 10)));
  return Math.round((toUtc(to) - toUtc(from)) / 86_400_000);
}

/**
 * 지금 열려 있거나 withinDays 일 안에 시작하는 것(팝업 · 전시 · 공연)만 고릅니다.
 * 순서: 열려 있는 것(곧 끝나는 것부터) → 곧 열릴 것(먼저 시작하는 것부터).
 */
export function upcomingPopups(festivals: Festival[], today: string, withinDays = 31): Festival[] {
  const open = festivals
    .filter((f) => isDated(f) && isOpenToday(f, today))
    .sort((a, b) => a.dates!.end.localeCompare(b.dates!.end));
  const soon = festivals
    .filter((f) => {
      if (!f.dates || f.dates.start <= today) return false;
      return daysBetween(today, f.dates.start) <= withinDays;
    })
    .sort((a, b) => a.dates!.start.localeCompare(b.dates!.start));
  return [...open, ...soon];
}

/** "2026-12-05" → "12.5" */
const short = (date: string) => `${Number(date.slice(5, 7))}.${Number(date.slice(8, 10))}`;

/** 안내 줄에 붙이는 상태 글: "진행 중 · 1.4까지" / "오늘 마지막 날" / "D-1 · 12.1 시작" */
export function popupStatusText(festival: Festival, today: string): string {
  const { dates } = festival;
  if (!dates) return "";
  if (isOpenToday(festival, today)) {
    if (dates.end === today) return "오늘 마지막 날";
    return `진행 중 · ${short(dates.end)}까지`;
  }
  return `D-${daysBetween(today, dates.start)} · ${short(dates.start)} 시작`;
}
