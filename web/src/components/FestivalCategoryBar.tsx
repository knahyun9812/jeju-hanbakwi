// 지역축제 분류 줄: 분류마다 아이콘을 붙여 공통 부품(IconCategoryBar)에 넘깁니다.
import {
  Drama,
  Flower2,
  Gift,
  LayoutGrid,
  Music,
  Sparkles,
  TreePine,
  UtensilsCrossed,
  WavesHorizontal,
  type LucideIcon,
} from "lucide-react";
import { IconCategoryBar } from "./IconCategoryBar";
import { FESTIVAL_CATEGORIES, type FestivalTag } from "@/lib/festivals";

// 분류 이름 → 아이콘. 분류를 더하면 여기에도 한 줄 더합니다.
const ICONS: Record<string, LucideIcon> = {
  전체: LayoutGrid,
  팝업: Sparkles,
  크리스마스: TreePine,
  "꽃 축제": Flower2,
  바다: WavesHorizontal,
  먹거리: UtensilsCrossed,
  전통문화: Drama,
  특산품: Gift,
  "공연 · 야경": Music,
};

const ITEMS = FESTIVAL_CATEGORIES.map(({ label, tag }) => ({ label, value: tag, Icon: ICONS[label] ?? LayoutGrid }));

export function FestivalCategoryBar({
  selected,
  onSelect,
}: {
  selected: FestivalTag | null;
  onSelect: (tag: FestivalTag | null) => void;
}) {
  return <IconCategoryBar items={ITEMS} selected={selected} onSelect={onSelect} ariaLabel="축제 분류" />;
}
