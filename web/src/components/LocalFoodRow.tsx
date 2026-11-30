// "시장에서 한입" 가로 스크롤 줄. 먹거리 이름 · 한 줄 설명 · 어느 시장에서 파는지.
import { UtensilsCrossed } from "lucide-react";
import { MARKETS, type LocalFood } from "@/lib/markets";

export function LocalFoodRow({ foods }: { foods: LocalFood[] }) {
  return (
    <div className="no-scrollbar -mx-4 flex gap-3 overflow-x-auto px-4 pb-1">
      {foods.map((food) => {
        const market = MARKETS.find((m) => m.id === food.marketId);
        return (
          <div
            key={food.name}
            className="flex w-60 shrink-0 items-start gap-3 rounded-card border border-line bg-surface p-4"
          >
            <span className="rounded-pill bg-primary/10 p-2 text-primary">
              <UtensilsCrossed size={18} aria-hidden="true" />
            </span>
            <div className="min-w-0 space-y-0.5">
              <p className="font-bold">{food.name}</p>
              <p className="text-sm text-muted">{food.summary}</p>
              {market && <p className="text-xs font-semibold text-secondary">{market.name}</p>}
            </div>
          </div>
        );
      })}
    </div>
  );
}
