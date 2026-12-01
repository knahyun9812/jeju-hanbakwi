// "언제 갈까요" 줄: 언제든 · 오늘 · 이번 주말 · 날짜 고르기 + 실내만 보기.
// 값은 받은 그대로 그리고, 바뀌면 알려 주기만 합니다(상태는 hooks/useFestivalExplorer).
import { CalendarDays, Umbrella } from "lucide-react";
import { WHEN_TEXT } from "@/lib/brand";
import type { When } from "@/lib/when";

type Props = {
  when: When;
  indoorOnly: boolean;
  today: string | null; // 날짜 고르기의 가장 이른 날
  onWhen: (when: When) => void;
  onIndoorOnly: (on: boolean) => void;
};

const chip = (on: boolean) =>
  `shrink-0 rounded-pill px-4 py-2 text-sm font-semibold transition-colors ${
    on ? "bg-ink text-white" : "border border-line bg-surface text-ink hover:border-primary"
  }`;

export function WhenBar({ when, indoorOnly, today, onWhen, onIndoorOnly }: Props) {
  const picked = when && when !== "today" && when !== "weekend" ? when : "";
  return (
    <div className="space-y-2">
      <p className="flex items-center gap-1 text-xs font-bold">
        <CalendarDays size={14} aria-hidden="true" /> {WHEN_TEXT.label}
      </p>
      <div className="no-scrollbar -mx-4 flex items-center gap-2 overflow-x-auto px-4" role="group" aria-label={WHEN_TEXT.label}>
        <button type="button" aria-pressed={when === null} onClick={() => onWhen(null)} className={chip(when === null)}>
          {WHEN_TEXT.any}
        </button>
        <button type="button" aria-pressed={when === "today"} onClick={() => onWhen("today")} className={chip(when === "today")}>
          {WHEN_TEXT.today}
        </button>
        <button
          type="button"
          aria-pressed={when === "weekend"}
          onClick={() => onWhen("weekend")}
          className={chip(when === "weekend")}
        >
          {WHEN_TEXT.weekend}
        </button>
        <label className={`${chip(Boolean(picked))} flex items-center gap-1`}>
          <span className="sr-only">{WHEN_TEXT.pickDate}</span>
          <input
            type="date"
            value={picked}
            min={today ?? undefined}
            onChange={(event) => onWhen(event.target.value || null)}
            className="bg-transparent text-sm outline-none"
            aria-label={WHEN_TEXT.pickDate}
          />
        </label>
        <button
          type="button"
          aria-pressed={indoorOnly}
          onClick={() => onIndoorOnly(!indoorOnly)}
          className={`${chip(indoorOnly)} flex items-center gap-1`}
        >
          <Umbrella size={14} aria-hidden="true" /> {WHEN_TEXT.indoorOnly}
        </button>
      </div>
    </div>
  );
}
