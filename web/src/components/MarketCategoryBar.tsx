// 전통시장 분류 줄: 분류마다 아이콘을 붙여 공통 부품(IconCategoryBar)에 넘깁니다.
import { CalendarDays, Cookie, Fish, LayoutGrid, Moon, Store, WavesHorizontal, type LucideIcon } from "lucide-react";
import { IconCategoryBar } from "./IconCategoryBar";
import { MARKET_CATEGORIES, type MarketTag } from "@/lib/markets";

// 분류 이름 → 아이콘. 분류를 더하면 여기에도 한 줄 더합니다.
const ICONS: Record<string, LucideIcon> = {
  전체: LayoutGrid,
  오일장: CalendarDays,
  상설시장: Store,
  야시장: Moon,
  "바닷가 시장": WavesHorizontal,
  해산물: Fish,
  간식: Cookie,
};

const ITEMS = MARKET_CATEGORIES.map(({ label, tag }) => ({ label, value: tag, Icon: ICONS[label] ?? LayoutGrid }));

export function MarketCategoryBar({
  selected,
  onSelect,
}: {
  selected: MarketTag | null;
  onSelect: (tag: MarketTag | null) => void;
}) {
  return <IconCategoryBar items={ITEMS} selected={selected} onSelect={onSelect} ariaLabel="시장 분류" />;
}
