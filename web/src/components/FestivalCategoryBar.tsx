// 문화생활 분류 줄: 앞쪽 다섯 칸은 분야(전시 · 팝업 · 축제 · 공연 · 스포츠), 뒤쪽은 축제의 성격(꽃 · 바다 …).
// 분류마다 아이콘을 붙여 공통 부품(IconCategoryBar)에 넘깁니다. 고른 칸은 label 로 알아봅니다.
import {
  Flower2,
  Gift,
  LayoutGrid,
  Palette,
  PartyPopper,
  Store,
  Theater,
  Trophy,
  UtensilsCrossed,
  Drama,
  WavesHorizontal,
  type LucideIcon,
} from "lucide-react";
import { IconCategoryBar } from "./IconCategoryBar";
import { FESTIVAL_CATEGORIES } from "@/lib/festivals";

// 분류 이름 → 아이콘. 분류를 더하면 여기에도 한 줄 더합니다.
const ICONS: Record<string, LucideIcon> = {
  전체: LayoutGrid,
  전시: Palette,
  팝업: Store,
  축제: PartyPopper,
  공연: Theater,
  스포츠: Trophy,
  "꽃 축제": Flower2,
  바다: WavesHorizontal,
  먹거리: UtensilsCrossed,
  전통문화: Drama,
  특산품: Gift,
};

const ITEMS = FESTIVAL_CATEGORIES.map(({ label }) => ({ label, value: label, Icon: ICONS[label] ?? LayoutGrid }));

export function FestivalCategoryBar({ selected, onSelect }: { selected: string; onSelect: (label: string) => void }) {
  return <IconCategoryBar items={ITEMS} selected={selected} onSelect={onSelect} ariaLabel="문화생활 분류" />;
}
