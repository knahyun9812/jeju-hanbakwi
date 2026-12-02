// 문화생활 분류 줄: 「전체」와 축제의 성격(꽃 · 바다 · 먹거리 · 특산품).
// 분야 아홉 칸(전시·예술 …)은 분야 아홉 칸 버튼(GenreGrid)이 맡아서 여기서는 뺍니다. 고른 칸은 label 로 알아봅니다.
import { Flower2, Gift, LayoutGrid, UtensilsCrossed, WavesHorizontal, type LucideIcon } from "lucide-react";
import { IconCategoryBar } from "./IconCategoryBar";
import { FESTIVAL_CATEGORIES } from "@/lib/festivals";

// 분류 이름 → 아이콘. 태그 칸을 더하면 여기에도 한 줄 더합니다.
const ICONS: Record<string, LucideIcon> = {
  전체: LayoutGrid,
  "꽃 축제": Flower2,
  바다: WavesHorizontal,
  먹거리: UtensilsCrossed,
  특산품: Gift,
};

const ITEMS = FESTIVAL_CATEGORIES.filter((c) => c.genre === null).map(({ label }) => ({
  label,
  value: label,
  Icon: ICONS[label] ?? LayoutGrid,
}));

export function FestivalCategoryBar({ selected, onSelect }: { selected: string; onSelect: (label: string) => void }) {
  return <IconCategoryBar items={ITEMS} selected={selected} onSelect={onSelect} ariaLabel="축제 성격으로 거르기" />;
}
