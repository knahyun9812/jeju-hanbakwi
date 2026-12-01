"use client";

// 제주 문화생활 화면: 소개 → 세 칸 검색바 → 분류 줄(전시 · 팝업 · 축제 · 공연 · 꽃 …) → 카드 그리드(곧 열리는 순, 끝난 것 빼고) → 특산품 줄.
// 숙소 예약 사이트의 배치(검색바 · 아이콘 분류 줄 · 큰 카드 그리드)만 참고했고, 색·문구는 우리 것입니다.
// 주소의 ?kind=exhibition 처럼 분야를 받아 처음부터 그 분야만 보여 줍니다(홈의 "분야별 전체 보기").
import { Suspense } from "react";
import { useSearchParams } from "next/navigation";
import { FestivalCard } from "@/components/FestivalCard";
import { FestivalCategoryBar } from "@/components/FestivalCategoryBar";
import { FestivalSearchPanel } from "@/components/FestivalSearchPanel";
import { InfoSiteLinks } from "@/components/InfoSiteLinks";
import { LoadState } from "@/components/LoadState";
import { SpecialtyRow } from "@/components/SpecialtyRow";
import { useFestivalExplorer } from "@/hooks/useFestivalExplorer";
import { parseKind, SPECIALTIES } from "@/lib/festivals";
import { FESTIVAL_TEXT } from "@/lib/brand";

// useSearchParams 는 주소를 읽을 때까지 기다려야 해서 Suspense 안에서 씁니다(Next.js 규칙).
export default function FestivalsPage() {
  return (
    <Suspense>
      <FestivalsFromUrl />
    </Suspense>
  );
}

function FestivalsFromUrl() {
  const kind = parseKind(useSearchParams().get("kind"));
  // 분야가 바뀐 주소로 다시 오면(key 가 바뀜) 거르는 조건을 그 분야로 새로 시작합니다.
  return <FestivalsView key={kind ?? "all"} initialKind={kind} />;
}

function FestivalsView({ initialKind }: { initialKind: ReturnType<typeof parseKind> }) {
  const explorer = useFestivalExplorer(initialKind);
  const { filter, festivals, currentMonth, status } = explorer;

  return (
    <div className="space-y-8">
      <section className="space-y-4 pt-2">
        <p className="text-sm font-semibold text-secondary">{FESTIVAL_TEXT.eyebrow}</p>
        <h1 className="text-3xl font-extrabold md:text-4xl">{FESTIVAL_TEXT.title}</h1>
        <p className="text-muted">{FESTIVAL_TEXT.description}</p>
        <FestivalSearchPanel
          region={filter.region}
          keyword={filter.keyword}
          month={filter.month}
          currentMonth={currentMonth}
          onRegion={explorer.setRegion}
          onKeyword={explorer.setKeyword}
          onMonth={explorer.setMonth}
        />
      </section>

      <FestivalCategoryBar selected={explorer.category} onSelect={explorer.setCategory} />

      <section aria-label="문화생활 목록" className="space-y-4">
        <h2 className="text-lg font-bold">
          {FESTIVAL_TEXT.listTitle(explorer.category === "전체" ? null : explorer.category, filter.month)}{" "}
          {status === "ready" && <span className="text-muted">{festivals.length}곳</span>}
        </h2>

        {status !== "ready" ? (
          <LoadState status={status} onRetry={explorer.retry} />
        ) : festivals.length === 0 ? (
          <div className="space-y-3 rounded-card border border-dashed border-line bg-surface p-8 text-center">
            <p className="font-semibold">{FESTIVAL_TEXT.empty}</p>
            <button
              type="button"
              onClick={explorer.reset}
              className="rounded-pill border border-line px-4 py-2 text-sm font-semibold hover:border-primary"
            >
              조건 지우기
            </button>
          </div>
        ) : (
          <div className="grid grid-cols-1 gap-x-6 gap-y-8 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
            {festivals.map((festival) => (
              <FestivalCard key={festival.id} festival={festival} today={explorer.today} />
            ))}
          </div>
        )}
      </section>

      <section aria-label="특산품" className="space-y-3">
        <h2 className="text-lg font-bold">{FESTIVAL_TEXT.specialtyHeading}</h2>
        <SpecialtyRow items={SPECIALTIES} festivals={explorer.allFestivals} />
      </section>

      <InfoSiteLinks />

      <p className="text-xs text-muted">{FESTIVAL_TEXT.notice}</p>
    </div>
  );
}
