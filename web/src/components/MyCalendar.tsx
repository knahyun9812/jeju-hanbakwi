"use client";

// 내 캘린더: 한 달 칸에 가고 싶은 곳의 행사 기간(띠) · 갈 날(주황 점) · 다녀온 날(체크)을 찍고,
// 날짜를 누르면 아래에 그날의 곳 목록을 보여 줍니다. 계산은 lib/calendar.ts 의 순수 함수가 합니다.
// 띠는 한 주 안에서 칸마다 같은 높이(줄)에 그려서 여러 날에 걸친 기간이 이어져 보이게 합니다. 칸이 좁아 3줄까지만 그리고 나머지는 "+n".
import { useState } from "react";
import Link from "next/link";
import { Check, ChevronLeft, ChevronRight } from "lucide-react";
import { dayItems, monthGrid, monthOf, periodBands, shiftMonth, type CalendarInput, type DayItemType } from "@/lib/calendar";
import { shortDay } from "@/lib/when";
import { MY_LIST_TEXT } from "@/lib/brand";

type Props = {
  input: CalendarInput;
  /** id → 상세 주소 */
  links: Map<string, string>;
  today: string | null;
};

const WEEK = ["일", "월", "화", "수", "목", "금", "토"];
const MAX_LANES = 3;
const BADGE: Record<DayItemType, string> = {
  visit: "bg-ink text-white",
  plan: "bg-primary text-white",
  period: "bg-secondary/15 text-secondary",
};

export function MyCalendar({ input, links, today }: Props) {
  const [picked, setPicked] = useState<{ month: string | null; day: string | null }>({ month: null, day: null });
  const month = picked.month ?? (today ? monthOf(today) : null);
  if (!month) return null; // 오늘을 아직 모름(서버에서 그리는 중)

  const selected = picked.day ?? (today && monthOf(today) === month ? today : null);
  const items = selected ? dayItems(selected, input) : [];
  const go = (n: number) => setPicked({ month: shiftMonth(month, n), day: null });

  return (
    <section aria-label={MY_LIST_TEXT.calendarHeading} className="space-y-3">
      <div className="space-y-1">
        <h2 className="text-lg font-bold">{MY_LIST_TEXT.calendarHeading}</h2>
        <p className="text-xs text-muted">{MY_LIST_TEXT.calendarHint}</p>
      </div>

      {/* 넓은 화면에서는 달력과 그날 목록을 나란히(달력이 지나치게 넓어지지 않게) */}
      <div className="space-y-3 lg:grid lg:grid-cols-[3fr_2fr] lg:items-start lg:gap-6 lg:space-y-0">
        <div className="rounded-card border border-line bg-surface p-3">
          <div className="mb-2 flex items-center justify-between gap-2">
            <button type="button" onClick={() => go(-1)} aria-label={MY_LIST_TEXT.prevMonth} className="rounded-pill p-2 hover:bg-sky">
              <ChevronLeft size={18} aria-hidden="true" />
            </button>
            <div className="flex items-center gap-2">
              <p className="font-bold" aria-live="polite">
                {MY_LIST_TEXT.monthTitle(month)}
              </p>
              {today && monthOf(today) !== month && (
                <button
                  type="button"
                  onClick={() => setPicked({ month: null, day: null })}
                  className="rounded-pill border border-line px-2 py-0.5 text-xs font-bold text-muted"
                >
                  {MY_LIST_TEXT.thisMonth}
                </button>
              )}
            </div>
            <button type="button" onClick={() => go(1)} aria-label={MY_LIST_TEXT.nextMonth} className="rounded-pill p-2 hover:bg-sky">
              <ChevronRight size={18} aria-hidden="true" />
            </button>
          </div>

          <ul className="mb-2 flex flex-wrap gap-x-3 gap-y-1 text-xs text-muted">
            <li className="inline-flex items-center gap-1">
              <span className="h-1.5 w-4 rounded-pill bg-secondary/50" aria-hidden="true" />
              {MY_LIST_TEXT.dayTypes.period}
            </li>
            <li className="inline-flex items-center gap-1">
              <span className="size-2 rounded-pill bg-primary" aria-hidden="true" />
              {MY_LIST_TEXT.dayTypes.plan}
            </li>
            <li className="inline-flex items-center gap-1">
              <Check size={12} strokeWidth={3} aria-hidden="true" />
              {MY_LIST_TEXT.dayTypes.visit}
            </li>
          </ul>

          <div className="grid grid-cols-7 text-center text-xs text-muted" aria-hidden="true">
            {WEEK.map((w, i) => (
              <span key={w} className={`py-1 ${i === 0 ? "text-primary" : ""}`}>
                {w}
              </span>
            ))}
          </div>
          {monthGrid(month).map((week, row) => (
            <div key={row} className="grid grid-cols-7">
              {week.map((day, col, days) => {
                if (!day) return <span key={col} className="border-t border-line" />;
                const here = dayItems(day, input);
                const plan = here.some((i) => i.type === "plan");
                const visit = here.some((i) => i.type === "visit");
                const inWeek = days.filter((d): d is string => d !== null);
                const bands = periodBands(inWeek[0], inWeek[inWeek.length - 1], input); // 주마다 줄 나누기
                const dayBands = bands.filter((b) => b.start <= day && day <= b.end);
                const hidden = dayBands.filter((b) => b.lane >= MAX_LANES).length;
                const counts = (["visit", "plan", "period"] as const)
                  .map((t) => [t, here.filter((i) => i.type === t).length] as const)
                  .filter(([, n]) => n > 0)
                  .map(([t, n]) => `${MY_LIST_TEXT.dayTypes[t]} ${n}`);
                return (
                  <button
                    key={day}
                    type="button"
                    onClick={() => setPicked({ month, day })}
                    aria-pressed={selected === day}
                    aria-label={[shortDay(day), ...counts].join(", ")}
                    className={`flex h-16 min-w-0 flex-col items-stretch gap-0.5 border-t border-line pt-1 ${
                      selected === day ? "bg-sky" : ""
                    }`}
                  >
                    <span
                      className={`mx-auto grid size-6 place-items-center rounded-pill text-xs ${
                        selected === day
                          ? "bg-ink font-bold text-white"
                          : day === today
                            ? "font-black text-primary"
                            : col === 0
                              ? "text-primary"
                              : ""
                      }`}
                    >
                      {Number(day.slice(8))}
                    </span>
                    {Array.from({ length: MAX_LANES }, (_, lane) => {
                      const band = dayBands.find((b) => b.lane === lane);
                      const left = band && (band.start === day || col === 0);
                      const right = band && (band.end === day || col === 6);
                      return (
                        <span
                          key={lane}
                          className={`h-1 ${band ? "bg-secondary/50" : ""} ${left ? "ml-1 rounded-l-pill" : ""} ${right ? "mr-1 rounded-r-pill" : ""}`}
                        />
                      );
                    })}
                    <span className="flex h-3 items-center justify-center gap-0.5 text-[10px] leading-none">
                      {plan && <span className="size-2 rounded-pill bg-primary" />}
                      {visit && <Check size={11} strokeWidth={3} />}
                      {hidden > 0 && <span className="text-muted">+{hidden}</span>}
                    </span>
                  </button>
                );
              })}
            </div>
          ))}
        </div>

        <div aria-live="polite" className="space-y-2">
          {!selected ? (
            <p className="text-sm text-muted">{MY_LIST_TEXT.pickDay}</p>
          ) : (
            <>
              <h3 className="font-bold">{shortDay(selected)}</h3>
              {items.length === 0 ? (
                <p className="rounded-card border border-dashed border-line bg-surface p-4 text-center text-sm">{MY_LIST_TEXT.dayEmpty}</p>
              ) : (
                <ul className="space-y-2">
                  {items.map((item) => (
                    <li key={`${item.type}-${item.id}`}>
                      <Link
                        href={links.get(item.id) ?? "#"}
                        className="flex items-center gap-2 rounded-card border border-line bg-surface px-3 py-2 text-sm"
                      >
                        <span className={`shrink-0 rounded-pill px-2 py-0.5 text-xs font-bold ${BADGE[item.type]}`}>
                          {MY_LIST_TEXT.dayTypes[item.type]}
                        </span>
                        <span className="min-w-0 truncate font-semibold">{item.name}</span>
                        <ChevronRight size={16} className="ml-auto shrink-0 text-muted" aria-hidden="true" />
                      </Link>
                    </li>
                  ))}
                </ul>
              )}
            </>
          )}
        </div>
      </div>
    </section>
  );
}
