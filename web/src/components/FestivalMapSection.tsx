"use client";

// 홈의 "제주 축제 · 팝업 지도": 제목 · 범례(색 = 시기, 모양 = 축제/팝업) → 제주도 전체 지도에 핀.
import { FestivalMapView } from "./FestivalMapView";
import { useJejuToday } from "@/hooks/useJejuToday";
import { countByStatus, festivalPins, type PinStatus } from "@/lib/festivalMap";
import { FESTIVALS, monthOf } from "@/lib/festivals";
import { FESTIVAL_TEXT } from "@/lib/brand";

const LEGEND: { status: PinStatus; label: string }[] = [
  { status: "now", label: "이번 달" },
  { status: "soon", label: "다음 달" },
  { status: "later", label: "그 밖의 달" },
];

export function FestivalMapSection() {
  const today = useJejuToday();
  const pins = festivalPins(FESTIVALS, today);
  const counts = countByStatus(pins);
  const popupCount = pins.filter((p) => p.popup).length;

  return (
    <section aria-label={FESTIVAL_TEXT.mapHeading} className="space-y-3">
      <div className="flex flex-wrap items-end justify-between gap-2">
        <div>
          <h2 className="text-lg font-bold">{FESTIVAL_TEXT.mapHeading}</h2>
          <p className="text-sm text-muted">
            {today === null ? FESTIVAL_TEXT.mapHint : `${monthOf(today)}월 기준 · ${FESTIVAL_TEXT.mapHint}`}
          </p>
        </div>
        {/* 핀 설명: 색은 열리는 시기, 모양은 축제(물방울) · 팝업(마름모). 날짜를 아직 모르면 개수 없이 보여 줍니다. */}
        <ul className="flex flex-wrap gap-x-3 gap-y-1 text-xs font-semibold" aria-label="핀 설명">
          {LEGEND.map(({ status, label }) => (
            <li key={status} className="flex items-center gap-1.5">
              <span className={`festival-dot festival-dot--${status}`} aria-hidden="true" />
              {label}
              {today !== null && <span className="text-muted">{counts[status]}</span>}
            </li>
          ))}
          <li className="flex items-center gap-1.5">
            <span className="festival-dot festival-dot--popup" aria-hidden="true" />
            팝업
            {today !== null && <span className="text-muted">{popupCount}</span>}
          </li>
        </ul>
      </div>
      <div className="h-[360px] overflow-hidden rounded-card border border-line md:h-[480px]">
        <FestivalMapView pins={pins} className="h-full w-full" />
      </div>
      <p className="text-xs text-muted">{FESTIVAL_TEXT.mapNotice}</p>
    </section>
  );
}
