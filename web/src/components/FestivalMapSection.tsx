"use client";

// 홈의 "제주 축제 지도": 제목 · 범례(이번 달 · 다음 달 · 그 밖) → 제주도 전체 지도에 축제 핀.
import { FestivalMapView } from "./FestivalMapView";
import { useJejuMonth } from "@/hooks/useJejuMonth";
import { countByStatus, festivalPins, type PinStatus } from "@/lib/festivalMap";
import { FESTIVALS } from "@/lib/festivals";
import { FESTIVAL_TEXT } from "@/lib/brand";

const LEGEND: { status: PinStatus; label: string }[] = [
  { status: "now", label: "이번 달" },
  { status: "soon", label: "다음 달" },
  { status: "later", label: "그 밖의 달" },
];

export function FestivalMapSection() {
  const currentMonth = useJejuMonth();
  const pins = festivalPins(FESTIVALS, currentMonth);
  const counts = countByStatus(pins);

  return (
    <section aria-label={FESTIVAL_TEXT.mapHeading} className="space-y-3">
      <div className="flex flex-wrap items-end justify-between gap-2">
        <div>
          <h2 className="text-lg font-bold">{FESTIVAL_TEXT.mapHeading}</h2>
          <p className="text-sm text-muted">
            {currentMonth === null ? FESTIVAL_TEXT.mapHint : `${currentMonth}월 기준 · ${FESTIVAL_TEXT.mapHint}`}
          </p>
        </div>
        {/* 핀 색 설명. 달을 아직 모르면(서버에서 그리는 중) 개수 없이 보여 줍니다. */}
        <ul className="flex gap-3 text-xs font-semibold" aria-label="핀 색 설명">
          {LEGEND.map(({ status, label }) => (
            <li key={status} className="flex items-center gap-1.5">
              <span className={`festival-dot festival-dot--${status}`} aria-hidden="true" />
              {label}
              {currentMonth !== null && <span className="text-muted">{counts[status]}</span>}
            </li>
          ))}
        </ul>
      </div>
      <div className="h-[360px] overflow-hidden rounded-card border border-line md:h-[480px]">
        <FestivalMapView pins={pins} className="h-full w-full" />
      </div>
      <p className="text-xs text-muted">{FESTIVAL_TEXT.mapNotice}</p>
    </section>
  );
}
