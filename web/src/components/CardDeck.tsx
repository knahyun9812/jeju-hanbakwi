"use client";

// 카드 묶음: 한 장에 작은 카드(사진 + 이름) 두 개를 위아래로 놓고 옆으로 넘겨 봅니다(손가락으로 밀기 · 화살표 버튼).
// 아래에 "1–2 / 32". 자세한 것은 상세 화면에 있어서 카드는 훑어보기 좋게 작게 둡니다.
// 넘기는 동작은 브라우저의 스크롤 스냅(CSS)에 맡기고, 몇 번째인지만 lib/deck.ts 로 셉니다.
import { useRef, useState } from "react";
import { ChevronLeft, ChevronRight } from "lucide-react";
import { MiniCard } from "./MiniCard";
import { deckIndex, pairCounter, pairs } from "@/lib/deck";
import type { Festival } from "@/lib/festivals";

const GAP = 16; // 카드 사이 간격(px). 아래 gap-4 와 맞춥니다.

export function CardDeck({ festivals }: { festivals: Festival[] }) {
  const ref = useRef<HTMLDivElement>(null);
  const [index, setIndex] = useState(0); // 몇 번째 장(두 카드 묶음)인지
  const pages = pairs(festivals);

  const step = () => ((ref.current?.firstElementChild as HTMLElement | null)?.offsetWidth ?? 0) + GAP;
  const onScroll = () => {
    const el = ref.current;
    if (el) setIndex(deckIndex(el.scrollLeft, el.scrollWidth - el.clientWidth, step(), pages.length));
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
        {pages.map((page) => (
          <div key={page[0].id} className="flex w-[72%] shrink-0 snap-start flex-col gap-3 sm:w-[300px]">
            {page.map((festival) => (
              <MiniCard key={festival.id} festival={festival} />
            ))}
          </div>
        ))}
      </div>
      <div className="flex items-center justify-center gap-4">
        <button type="button" onClick={() => go(index - 1)} disabled={index === 0} aria-label="이전 카드" className={arrow}>
          <ChevronLeft size={18} aria-hidden="true" />
        </button>
        <span className="min-w-16 text-center text-sm font-bold" aria-live="polite">
          {pairCounter(index, festivals.length)}
        </span>
        <button
          type="button"
          onClick={() => go(index + 1)}
          disabled={index >= pages.length - 1}
          aria-label="다음 카드"
          className={arrow}
        >
          <ChevronRight size={18} aria-hidden="true" />
        </button>
      </div>
    </div>
  );
}
