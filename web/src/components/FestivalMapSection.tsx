"use client";

// 홈의 "제주 문화생활 지도": 지도(components/CultureMap, 모든 행사) → 지도 바로 아래 "분야별로 보기"(아홉 칸 3 × 3).
import { CultureHighlights } from "./CultureHighlights";
import { CultureMap } from "./CultureMap";
import { LoadState } from "./LoadState";
import { useFestivals } from "@/hooks/useFestivals";
import { useJejuToday } from "@/hooks/useJejuToday";
import { FESTIVAL_TEXT } from "@/lib/brand";

export function FestivalMapSection() {
  const today = useJejuToday();
  const { festivals, status, retry } = useFestivals();

  return (
    <section aria-label={FESTIVAL_TEXT.mapHeading} className="space-y-3">
      {/* 서버에서 받기 전 · 실패하면 지도 대신 안내 상자. 서버가 꺼져 있어도 홈 화면은 그대로 열립니다. */}
      {status !== "ready" ? (
        <>
          <h2 className="text-lg font-bold">{FESTIVAL_TEXT.mapHeading}</h2>
          <LoadState status={status} onRetry={retry} />
        </>
      ) : (
        <>
          <CultureMap festivals={festivals} today={today} />
          <CultureHighlights festivals={festivals} today={today} />
        </>
      )}
    </section>
  );
}
