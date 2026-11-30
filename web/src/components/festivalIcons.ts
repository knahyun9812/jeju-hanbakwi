// 픽토그램 이름(lib/festivals.ts 의 FestivalIcon) → 실제 아이콘(lucide). 지도 핀과 카드가 함께 씁니다.
// 새 축제에 어울리는 그림이 없으면 https://lucide.dev/icons 에서 골라 여기에 한 줄 더합니다.
import {
  Citrus,
  Drama,
  Fish,
  Flame,
  Flower,
  Flower2,
  Sailboat,
  Shell,
  Sprout,
  Store,
  Sunrise,
  Wheat,
  type LucideIcon,
} from "lucide-react";
import type { FestivalIcon } from "@/lib/festivals";

export const FESTIVAL_ICONS: Record<FestivalIcon, LucideIcon> = {
  sunrise: Sunrise, // 성산일출축제
  flame: Flame, // 들불축제
  blossom: Flower2, // 벚꽃
  flower: Flower, // 유채꽃
  wheat: Wheat, // 청보리
  sprout: Sprout, // 고사리
  sailboat: Sailboat, // 테우(전통 뗏목)
  shell: Shell, // 해녀 · 소라
  drama: Drama, // 탐라문화제(민속 공연)
  fish: Fish, // 방어
  citrus: Citrus, // 감귤
  store: Store, // 팝업(기간 한정 가게)
};
