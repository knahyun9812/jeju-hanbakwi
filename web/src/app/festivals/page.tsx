"use client";

// 제주 지역축제 화면: 소개 → 세 칸 검색바 → 분류 줄 → 축제 카드 그리드(곧 열리는 순) → 특산품 줄.
// 숙소 예약 사이트의 배치(검색바 · 아이콘 분류 줄 · 큰 카드 그리드)만 참고했고, 색·문구는 우리 것입니다.
import Link from "next/link";
import { FestivalCard } from "@/components/FestivalCard";
import { FestivalCategoryBar } from "@/components/FestivalCategoryBar";
import { FestivalSearchPanel } from "@/components/FestivalSearchPanel";
import { SpecialtyRow } from "@/components/SpecialtyRow";
import { useFestivalExplorer } from "@/hooks/useFestivalExplorer";
import { SPECIALTIES } from "@/lib/festivals";
import { FESTIVAL_TEXT, MARKET_TEXT } from "@/lib/brand";

export default function FestivalsPage() {
  const explorer = useFestivalExplorer();
  const { filter, festivals, currentMonth } = explorer;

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

      <FestivalCategoryBar selected={filter.tag} onSelect={explorer.setTag} />

      <section aria-label="축제 목록" className="space-y-4">
        <h2 className="text-lg font-bold">
          {filter.month ? `${filter.month}월에 열리는 축제` : FESTIVAL_TEXT.listHeading}{" "}
          <span className="text-muted">{festivals.length}곳</span>
        </h2>

        {festivals.length === 0 ? (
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
              <FestivalCard key={festival.id} festival={festival} currentMonth={currentMonth} />
            ))}
          </div>
        )}
      </section>

      <section aria-label="특산품" className="space-y-3">
        <h2 className="text-lg font-bold">{FESTIVAL_TEXT.specialtyHeading}</h2>
        <SpecialtyRow items={SPECIALTIES} />
      </section>

      {/* 축제 다녀오는 길에 들를 시장으로 이어 줍니다(키워드: 시장 탐방). */}
      <Link
        href="/markets"
        className="flex items-center justify-between gap-4 rounded-card border border-line bg-surface p-5 hover:border-primary"
      >
        <span>
          <span className="block font-bold">{FESTIVAL_TEXT.marketLinkTitle}</span>
          <span className="block text-sm text-muted">{MARKET_TEXT.promoBody}</span>
        </span>
        <span className="shrink-0 text-sm font-semibold text-secondary">{MARKET_TEXT.nav} 보기</span>
      </Link>

      <p className="text-xs text-muted">{FESTIVAL_TEXT.notice}</p>
    </div>
  );
}
