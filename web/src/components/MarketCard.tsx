// 시장 카드: 대체 그림(사진 자리) → 동네 · 장날 → 이름 → 한 줄 소개 → 대표 먹거리.
// 사진이 아직 없어서 docs/design.md 의 "대체 그림"(분류별 그라데이션 + 아이콘)을 씁니다.
import { CalendarDays, Moon, Store, WavesHorizontal } from "lucide-react";
import { isOpenOnDay, marketDaysLabel, type Market } from "@/lib/markets";

function Cover({ market }: { market: Market }) {
  // 바닷가 = 틸, 야시장 = 차콜, 그 밖 = 오렌지·모래
  const tone = market.tags.includes("바닷가")
    ? "from-secondary/25 to-secondary/5 text-secondary"
    : market.tags.includes("야시장")
      ? "from-ink/80 to-ink/50 text-primary"
      : "from-primary/25 to-sand text-primary";
  const Icon = market.tags.includes("바닷가")
    ? WavesHorizontal
    : market.tags.includes("야시장")
      ? Moon
      : market.marketDays
        ? CalendarDays
        : Store;
  return (
    <div className={`flex aspect-[4/3] items-center justify-center rounded-card bg-linear-to-br ${tone}`}>
      <Icon size={44} strokeWidth={1.4} aria-hidden="true" />
    </div>
  );
}

export function MarketCard({ market, today }: { market: Market; today: number | null }) {
  const openToday = today !== null && market.marketDays !== null && isOpenOnDay(market, today);
  return (
    <article className="group space-y-2.5">
      <div className="relative">
        <Cover market={market} />
        {openToday && (
          <span className="absolute left-3 top-3 rounded-pill bg-surface px-3 py-1 text-xs font-bold shadow-sm">
            오늘 장날
          </span>
        )}
      </div>
      <div className="space-y-0.5">
        <div className="flex items-center justify-between gap-2 text-sm">
          <h3 className="truncate font-bold">{market.name}</h3>
          <span className="shrink-0 text-xs font-semibold text-secondary">{marketDaysLabel(market)}</span>
        </div>
        <p className="text-sm text-muted">
          {market.region} {market.area} · {market.hours}
        </p>
        <p className="line-clamp-2 text-sm">{market.summary}</p>
        <p className="pt-1 text-sm">
          <span className="font-semibold">맛보기</span>{" "}
          <span className="text-muted">{market.foods.join(" · ")}</span>
        </p>
      </div>
    </article>
  );
}
