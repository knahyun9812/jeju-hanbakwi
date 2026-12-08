"use client";

// 카드 묶음: 한 장에 작은 카드(사진 + 이름) 두 개를 위아래로 놓고 옆으로 넘겨 봅니다(손가락으로 밀기 · 양옆 화살표).
// 옆 장을 반쯤 잘라 보여 주는 대신 장을 통째로만 보이고, 양옆 화살표로 「옆으로 넘길 수 있다」를 알립니다.
// 휴대폰은 한 장, 넓은 화면은 두세 장을 나란히. 아래에 "1–2 / 32".
// 자세한 것은 상세 화면에 있어서 카드는 훑어보기 좋게 작게 둡니다.
// 넘기는 동작은 브라우저의 스크롤 스냅(CSS)에 맡기고, 몇 번째인지만 lib/deck.ts 로 셉니다.
import { useEffect, useRef, useState } from "react";
import { ChevronLeft, ChevronRight } from "lucide-react";
import { MiniCard } from "./MiniCard";
import { deckIndex, pairCounter, pairs } from "@/lib/deck";
import type { Festival } from "@/lib/festivals";

const GAP = 16; // 카드 사이 간격(px). 아래 gap-4 와 맞춥니다.

export function CardDeck({ festivals }: { festivals: Festival[] }) {
  const ref = useRef<HTMLDivElement>(null);
  const [index, setIndex] = useState(0); // 몇 번째 장(두 카드 묶음)인지
  // 끝까지 갔는지(넓은 화면은 마지막 몇 장이 함께 보여 index 만으로는 모름) → 다음 화살표를 끕니다.
  const [atEnd, setAtEnd] = useState(false);
  const pages = pairs(festivals);

  const step = () => ((ref.current?.firstElementChild as HTMLElement | null)?.offsetWidth ?? 0) + GAP;
  const onScroll = () => {
    const el = ref.current;
    if (!el) return;
    setIndex(deckIndex(el.scrollLeft, el.scrollWidth - el.clientWidth, step(), pages.length));
    setAtEnd(el.scrollLeft >= el.scrollWidth - el.clientWidth - 2);
  };
  // 처음 그릴 때 · 화면 폭이 바뀔 때도 끝인지 다시 봅니다(넓은 화면에서 장이 다 들어가면 처음부터 끝).
  useEffect(() => {
    const check = () => {
      const el = ref.current;
      if (el) setAtEnd(el.scrollLeft >= el.scrollWidth - el.clientWidth - 2);
    };
    check();
    window.addEventListener("resize", check);
    return () => window.removeEventListener("resize", check);
  }, [pages.length]);
  const go = (to: number) => ref.current?.scrollTo({ left: to * step(), behavior: "smooth" });

  const arrow =
    "shrink-0 rounded-pill border border-line bg-surface p-2 text-ink shadow-sm disabled:opacity-25 disabled:shadow-none";
  return (
    <div className="space-y-2">
      <div className="flex items-center gap-2">
        <button type="button" onClick={() => go(index - 1)} disabled={index === 0} aria-label="이전 카드" className={arrow}>
          <ChevronLeft size={20} aria-hidden="true" />
        </button>
        <div
          ref={ref}
          onScroll={onScroll}
          role="region"
          aria-roledescription="카드 묶음"
          aria-label="옆으로 넘겨 보는 카드"
          className="no-scrollbar flex min-w-0 flex-1 snap-x snap-mandatory gap-4 overflow-x-auto py-1"
        >
          {pages.map((page) => (
            <div
              key={page[0].id}
              className="flex w-full shrink-0 snap-start flex-col gap-3 sm:w-[calc((100%-16px)/2)] lg:w-[calc((100%-32px)/3)]"
            >
              {page.map((festival) => (
                <MiniCard key={festival.id} festival={festival} />
              ))}
            </div>
          ))}
        </div>
        <button
          type="button"
          onClick={() => go(index + 1)}
          disabled={index >= pages.length - 1 || atEnd}
          aria-label="다음 카드"
          className={arrow}
        >
          <ChevronRight size={20} aria-hidden="true" />
        </button>
      </div>
      <p className="text-center text-sm font-bold" aria-live="polite">
        {pairCounter(index, festivals.length)}
      </p>
    </div>
  );
}
