"use client";

// 나만의 리스트 카드 아래 한 줄: 가고 싶은 곳이면 날짜를 골라 "다녀왔어요", 다녀온 곳이면 다녀온 날 + "되돌리기".
// 날짜는 기본이 오늘이고, 앞으로의 날은 고를 수 없게 합니다(다녀온 날이므로).
import { useState } from "react";
import { Check, Undo2 } from "lucide-react";
import { shortDay } from "@/lib/when";
import { MY_LIST_TEXT } from "@/lib/brand";

type Props = {
  name: string;
  today: string | null;
  /** 다녀온 날. 없으면 아직 가고 싶은 곳 */
  visitedOn?: string;
  onVisit: (date: string) => void;
  onUndo: () => void;
};

export function VisitBar({ name, today, visitedOn, onVisit, onUndo }: Props) {
  const [picked, setPicked] = useState<string | null>(null);
  const date = picked ?? today;

  if (visitedOn) {
    return (
      <div className="flex items-center justify-between gap-2 rounded-card bg-surface px-3 py-2 text-sm">
        <span className="font-semibold">{MY_LIST_TEXT.visitedOn(shortDay(visitedOn))}</span>
        <button
          type="button"
          onClick={onUndo}
          aria-label={`${name} ${MY_LIST_TEXT.undo}`}
          className="inline-flex items-center gap-1 rounded-pill border border-line px-3 py-1.5 text-xs font-bold text-muted"
        >
          <Undo2 size={14} aria-hidden="true" />
          {MY_LIST_TEXT.undo}
        </button>
      </div>
    );
  }

  return (
    <div className="flex items-center gap-2 rounded-card bg-surface px-3 py-2 text-sm">
      <label className="flex min-w-0 flex-1 items-center gap-2">
        <span className="shrink-0 text-xs text-muted">{MY_LIST_TEXT.visitDate}</span>
        <input
          type="date"
          value={date ?? ""}
          max={today ?? undefined}
          onChange={(event) => setPicked(event.target.value || null)}
          className="min-w-0 flex-1 rounded-card border border-line bg-surface px-2 py-1 text-sm"
        />
      </label>
      <button
        type="button"
        disabled={!date}
        onClick={() => date && onVisit(date)}
        aria-label={`${name} ${MY_LIST_TEXT.visit}`}
        className="inline-flex shrink-0 items-center gap-1 rounded-pill bg-ink px-3 py-1.5 text-xs font-bold text-white disabled:opacity-40"
      >
        <Check size={14} aria-hidden="true" />
        {MY_LIST_TEXT.visit}
      </button>
    </div>
  );
}
