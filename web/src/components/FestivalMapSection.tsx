"use client";

// 홈의 "제주 문화생활 지도": 제목 · 범례(색 = 시기, 모양 = 축제/날짜가 정해진 것) → 제주도 전체 지도에 핀
// → 지도 바로 아래 "분야별로 보기"(전시 · 팝업 · 축제 · 공연 네 버튼).
import { Fish, Store } from "lucide-react";
import { CultureHighlights } from "./CultureHighlights";
import { FestivalMapView } from "./FestivalMapView";
import { LoadState } from "./LoadState";
import { useFestivals } from "@/hooks/useFestivals";
import { useJejuToday } from "@/hooks/useJejuToday";
import { countByKind } from "@/lib/culture";
import { countByStatus, festivalPins, type PinStatus } from "@/lib/festivalMap";
import { monthOf } from "@/lib/festivals";
import { FESTIVAL_TEXT } from "@/lib/brand";

const LEGEND: { status: PinStatus; label: string }[] = [
  { status: "now", label: "이번 달" },
  { status: "soon", label: "다음 달" },
  { status: "later", label: "그 밖의 달" },
];

export function FestivalMapSection() {
  const today = useJejuToday();
  const { festivals, status, retry } = useFestivals();
  const pins = festivalPins(festivals, today);
  const counts = countByStatus(pins);
  // 범례 숫자는 핀 수가 아니라 행사 수(전시 · 공연은 공연장 핀 하나에 여러 건이 묶여 있음)
  const kinds = today === null ? null : countByKind(festivals, today);

  return (
    <section aria-label={FESTIVAL_TEXT.mapHeading} className="space-y-3">
      <div className="flex flex-wrap items-end justify-between gap-2">
        <div>
          <h2 className="text-lg font-bold">{FESTIVAL_TEXT.mapHeading}</h2>
          <p className="text-sm text-muted">
            {today === null ? FESTIVAL_TEXT.mapHint : `${monthOf(today)}월 기준 · ${FESTIVAL_TEXT.mapHint}`}
          </p>
        </div>
        {/* 핀 설명: 색은 열리는 시기, 모양은 축제(동그라미) · 팝업 · 전시 · 공연(둥근 네모). 날짜를 아직 모르면 개수 없이 보여 줍니다. */}
        <ul className="flex flex-wrap gap-x-3 gap-y-1 text-xs font-semibold" aria-label="핀 설명">
          {LEGEND.map(({ status: pinStatus, label }) => (
            <li key={pinStatus} className="flex items-center gap-1.5">
              <span className={`festival-dot festival-dot--${pinStatus}`} aria-hidden="true" />
              {label}
              {today !== null && status === "ready" && <span className="text-muted">{counts[pinStatus]}</span>}
            </li>
          ))}
          {/* 모양 설명: 축제는 동그라미 안에 그 축제의 그림, 날짜가 정해진 것은 둥근 네모(전시 · 공연은 공연장마다 핀 하나) */}
          <li className="flex items-center gap-1.5">
            <span className="inline-flex h-4 w-4 items-center justify-center rounded-pill bg-ink text-white" aria-hidden="true">
              <Fish size={10} strokeWidth={2.5} />
            </span>
            축제
            {kinds && status === "ready" && <span className="text-muted">{kinds.festival}</span>}
          </li>
          <li className="flex items-center gap-1.5">
            <span className="inline-flex h-4 w-4 items-center justify-center rounded-[4px] bg-ink text-white" aria-hidden="true">
              <Store size={10} strokeWidth={2.5} />
            </span>
            팝업 · 전시 · 공연
            {kinds && status === "ready" && (
              <span className="text-muted">{kinds.popup + kinds.exhibition + kinds.performance}</span>
            )}
          </li>
        </ul>
      </div>
      {/* 서버에서 받기 전 · 실패하면 지도 대신 안내 상자. 서버가 꺼져 있어도 홈 화면은 그대로 열립니다. */}
      {status !== "ready" ? (
        <LoadState status={status} onRetry={retry} />
      ) : (
        <>
          <div className="h-[360px] overflow-hidden rounded-card border border-line md:h-[480px]">
            <FestivalMapView pins={pins} className="h-full w-full" />
          </div>
          <p className="text-xs text-muted">
            {FESTIVAL_TEXT.mapNotice}{" "}
            <a href={FESTIVAL_TEXT.mapSourceUrl} target="_blank" rel="noreferrer" className="underline">
              {FESTIVAL_TEXT.mapSource}
            </a>
          </p>
          <CultureHighlights festivals={festivals} today={today} />
        </>
      )}
    </section>
  );
}
