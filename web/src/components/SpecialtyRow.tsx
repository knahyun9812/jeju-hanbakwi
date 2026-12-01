// "축제에서 만나는 특산품" 가로 스크롤 줄. 특산품 이름 · 제철 · 어느 축제에서 만나는지.
import { Gift } from "lucide-react";
import type { Festival, Specialty } from "@/lib/festivals";

export function SpecialtyRow({ items, festivals }: { items: Specialty[]; festivals: Festival[] }) {
  return (
    <div className="no-scrollbar -mx-4 flex gap-3 overflow-x-auto px-4 pb-1">
      {items.map((item) => {
        const festival = festivals.find((f) => f.id === item.festivalId);
        return (
          <div key={item.name} className="flex w-56 shrink-0 items-start gap-3 rounded-card border border-line bg-surface p-4">
            <span className="rounded-pill bg-primary/10 p-2 text-primary">
              <Gift size={18} aria-hidden="true" />
            </span>
            <div className="min-w-0 space-y-0.5">
              <p className="font-bold">{item.name}</p>
              <p className="text-sm text-muted">제철 {item.season}</p>
              {festival && <p className="text-xs font-semibold text-secondary">{festival.name}</p>}
            </div>
          </div>
        );
      })}
    </div>
  );
}
