"use client";

// 카드 묶음: 큰 카드를 한 장씩 옆으로 넘겨 봅니다(손가락으로 밀기 · 화살표 버튼). 아래에 "3 / 32".
// 넘기는 동작은 브라우저의 스크롤 스냅(CSS)에 맡기고, 몇 번째인지만 lib/deck.ts 로 셉니다.
import { useRef, useState } from "react";
import { ChevronLeft, ChevronRight } from "lucide-react";
import { DeckCard } from "./DeckCard";
import { deckCounter, deckIndex } from "@/lib/deck";
import type { Festival } from "@/lib/festivals";

const GAP = 16; // 카드 사이 간격(px). 아래 gap-4 와 맞춥니다.

export function CardDeck({ festivals, today }: { festivals: Festival[]; today: string | null }) {
  const ref = useRef<HTMLDivElement>(null);
  const [index, setIndex] = useState(0);

  const step = () => ((ref.current?.firstElementChild as HTMLElement | null)?.offsetWidth ?? 0) + GAP;
  const onScroll = () => {
    const el = ref.current;
    if (el) setIndex(deckIndex(el.scrollLeft, el.scrollWidth - el.clientWidth, step(), festivals.length));
  };
  const go = (to: number) => ref.current?.scrollTo({ left: to * step(), behavior: "smooth" });

  const arrow = "rounded-pill border border-line bg-surface p-2 disabled:opacity-30";
  return (
    <div className="space-y-3">
      <div
        ref={ref}
        onScroll={onScroll}
        role="region"
        aria-roledescription="카드 묶음"
        aria-label="옆으로 넘겨 보는 카드"
        className="no-scrollbar -mx-4 flex snap-x snap-mandatory scroll-px-4 gap-4 overflow-x-auto px-4 pb-2"
      >
        {festivals.map((festival) => (
          <div key={festival.id} className="w-[85%] shrink-0 snap-start sm:w-[360px]">
            <DeckCard festival={festival} today={today} />
          </div>
        ))}
      </div>
      <div className="flex items-center justify-center gap-4">
        <button type="button" onClick={() => go(index - 1)} disabled={index === 0} aria-label="이전 카드" className={arrow}>
          <ChevronLeft size={18} aria-hidden="true" />
        </button>
        <span className="min-w-16 text-center text-sm font-bold" aria-live="polite">
          {deckCounter(index, festivals.length)}
        </span>
        <button
          type="button"
          onClick={() => go(index + 1)}
          disabled={index >= festivals.length - 1}
          aria-label="다음 카드"
          className={arrow}
        >
          <ChevronRight size={18} aria-hidden="true" />
        </button>
      </div>
    </div>
  );
}
