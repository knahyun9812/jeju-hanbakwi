// 오일장 장날 계산. 날짜는 모두 "2026-12-03" 글자(제주 날짜)입니다.
// 서버도 next_market_day 를 주지만, 화면을 오래 켜 두면 자정이 지나 낡을 수 있어 오늘 날짜로 다시 셉니다.
import { addDays } from "./when";

/** 그 날이 장날인지: 날짜 끝자리(0 은 10)가 장날 끝자리 목록에 있으면 장날. 31일은 1 · 6 장만 섭니다. */
export function isMarketDay(day: string, marketDays: number[]): boolean {
  const date = Number(day.slice(8, 10));
  return marketDays.includes(date % 10 === 0 ? 10 : date % 10);
}

/** 오늘부터 센 다음 장날(오늘이 장날이면 오늘). 목록이 비었으면 null */
export function nextMarketDay(today: string, marketDays: number[]): string | null {
  if (marketDays.length === 0) return null;
  for (let n = 0; n < 11; n += 1) {
    const day = addDays(today, n);
    if (isMarketDay(day, marketDays)) return day;
  }
  return null;
}

/** [2, 7] → "2 · 7일" */
export function marketDaysText(marketDays: number[]): string {
  return `${marketDays.join(" · ")}일`;
}

/** 카드 · 상세에 쓰는 한 줄: "오늘 열려요" / "다음 장 12월 9일" */
export function marketDayLabel(next: string | null, today: string): string {
  if (next === null) return "";
  if (next === today) return "오늘 열려요";
  return `다음 장 ${Number(next.slice(5, 7))}월 ${Number(next.slice(8, 10))}일`;
}
