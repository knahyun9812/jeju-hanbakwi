"use client";

// "제주 문화생활 지도": 제목 · 범례(색 = 분야, 크기 · 흐림 = 시기, 모양 = 축제/날짜가 정해진 것) → 제주도 전체 지도에 핀 → 출처 안내.
// 어떤 행사를 핀으로 올릴지는 부르는 쪽이 정합니다(첫 화면은 어디로 · 무엇을 · 언제로 거른 것, 나만의 리스트는 담은 것).
// 제목 · 안내 문구도 부르는 쪽이 바꿀 수 있습니다(나만의 리스트는 「담은 곳 지도」).
import { Fish, Store } from "lucide-react";
import { FestivalMapView } from "./FestivalMapView";
import { countByGenre, countPinShapes } from "@/lib/culture";
import { festivalPins } from "@/lib/festivalMap";
import { GENRES, monthOf, type Festival } from "@/lib/festivals";
import type { FestivalPin } from "@/lib/festivalMap";
import { FESTIVAL_TEXT } from "@/lib/brand";

type Props = {
  festivals: Festival[];
  today: string | null;
  heading?: string;
  hint?: string;
  /** 행사 말고 더 꽂을 핀(나만의 리스트에 담은 특별한 제주). 범례 개수에는 넣지 않습니다. */
  extraPins?: FestivalPin[];
};

export function CultureMap({
  festivals,
  today,
  heading = FESTIVAL_TEXT.mapHeading,
  hint = FESTIVAL_TEXT.mapHint,
  extraPins = [],
}: Props) {
  const pins = [...festivalPins(festivals, today), ...extraPins];
  // 범례 숫자는 핀 수가 아니라 행사 수(전시 · 공연은 공연장 핀 하나에 여러 건이 묶여 있음)
  const shapes = today === null ? null : countPinShapes(festivals, today);
  const genreCounts = today === null ? null : countByGenre(festivals, today);
  // 고른 조건에 행사가 있는 분야만 범례에 보입니다(날짜를 아직 모르면 아홉 칸 모두)
  const legend = GENRES.filter(({ genre }) => !genreCounts || genreCounts[genre] > 0);

  return (
    <div className="space-y-3">
      <div className="flex flex-wrap items-end justify-between gap-2">
        <div>
          <h2 className="text-lg font-bold">{heading}</h2>
          <p className="text-sm text-muted">
            {today === null ? hint : `${monthOf(today)}월 기준 · ${hint}`}
          </p>
        </div>
        {/* 핀 설명: 색은 분야, 모양은 축제(동그라미) · 팝업 · 전시 · 공연(둥근 네모). 날짜를 아직 모르면 개수 없이 보여 줍니다. */}
        <ul className="flex flex-wrap gap-x-3 gap-y-1 text-xs font-semibold" aria-label="핀 설명">
          {legend.map(({ genre, label }) => (
            <li key={genre} className="flex items-center gap-1.5">
              <span className="festival-dot" style={{ background: `var(--genre-${genre})` }} aria-hidden="true" />
              {label}
              {genreCounts && <span className="text-muted">{genreCounts[genre]}</span>}
            </li>
          ))}
          {/* 모양 설명: 축제는 동그라미 안에 그 축제의 그림, 날짜가 정해진 것은 둥근 네모(전시 · 공연은 공연장마다 핀 하나) */}
          <li className="flex items-center gap-1.5">
            <span className="inline-flex h-4 w-4 items-center justify-center rounded-pill bg-ink text-white" aria-hidden="true">
              <Fish size={10} strokeWidth={2.5} />
            </span>
            축제
            {shapes && <span className="text-muted">{shapes.yearly}</span>}
          </li>
          <li className="flex items-center gap-1.5">
            <span className="inline-flex h-4 w-4 items-center justify-center rounded-[4px] bg-ink text-white" aria-hidden="true">
              <Store size={10} strokeWidth={2.5} />
            </span>
            팝업 · 전시 · 공연
            {shapes && <span className="text-muted">{shapes.dated}</span>}
          </li>
          <li className="text-muted">{FESTIVAL_TEXT.mapSizeHint}</li>
        </ul>
      </div>
      <div className="h-[360px] overflow-hidden rounded-card border border-line md:h-[480px]">
        <FestivalMapView pins={pins} className="h-full w-full" />
      </div>
      <p className="text-xs text-muted">
        {FESTIVAL_TEXT.mapNotice}{" "}
        <a href={FESTIVAL_TEXT.mapSourceUrl} target="_blank" rel="noreferrer" className="underline">
          {FESTIVAL_TEXT.mapSource}
        </a>
      </p>
    </div>
  );
}
