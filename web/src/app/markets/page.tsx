"use client";

// 제주 전통시장 화면: 소개 → 세 칸 검색바 → 분류 줄 → 시장 카드 그리드 → 시장 먹거리 줄.
// 숙소 예약 사이트의 배치(검색바 · 아이콘 분류 줄 · 큰 카드 그리드)만 참고했고, 색·문구는 우리 것입니다.
import { LocalFoodRow } from "@/components/LocalFoodRow";
import { MarketCard } from "@/components/MarketCard";
import { MarketCategoryBar } from "@/components/MarketCategoryBar";
import { MarketSearchPanel } from "@/components/MarketSearchPanel";
import { useMarketExplorer } from "@/hooks/useMarketExplorer";
import { LOCAL_FOODS } from "@/lib/markets";
import { MARKET_TEXT } from "@/lib/brand";

export default function MarketsPage() {
  const explorer = useMarketExplorer();
  const { filter, markets, today } = explorer;

  return (
    <div className="space-y-8">
      <section className="space-y-4 pt-2">
        <p className="text-sm font-semibold text-secondary">{MARKET_TEXT.eyebrow}</p>
        <h1 className="text-3xl font-extrabold md:text-4xl">{MARKET_TEXT.title}</h1>
        <p className="text-muted">{MARKET_TEXT.description}</p>
        <MarketSearchPanel
          region={filter.region}
          keyword={filter.keyword}
          openTodayOnly={filter.openTodayOnly}
          today={today}
          onRegion={explorer.setRegion}
          onKeyword={explorer.setKeyword}
          onToggleToday={explorer.toggleOpenToday}
        />
      </section>

      <MarketCategoryBar selected={filter.tag} onSelect={explorer.setTag} />

      <section aria-label="시장 목록" className="space-y-4">
        <h2 className="text-lg font-bold">
          {filter.openTodayOnly ? MARKET_TEXT.todayHeading : MARKET_TEXT.listHeading}{" "}
          <span className="text-muted">{markets.length}곳</span>
        </h2>

        {markets.length === 0 ? (
          <div className="space-y-3 rounded-card border border-dashed border-line bg-surface p-8 text-center">
            <p className="font-semibold">{MARKET_TEXT.empty}</p>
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
            {markets.map((market) => (
              <MarketCard key={market.id} market={market} today={today} />
            ))}
          </div>
        )}
      </section>

      <section aria-label="시장 먹거리" className="space-y-3">
        <h2 className="text-lg font-bold">{MARKET_TEXT.foodHeading}</h2>
        <LocalFoodRow foods={LOCAL_FOODS} />
      </section>

      <p className="text-xs text-muted">{MARKET_TEXT.notice}</p>
    </div>
  );
}
