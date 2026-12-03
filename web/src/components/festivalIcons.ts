// 픽토그램 이름(lib/festivals.ts 의 FestivalIcon) → 실제 아이콘(lucide). 지도 핀과 카드가 함께 씁니다.
// 새 축제에 어울리는 그림이 없으면 https://lucide.dev/icons 에서 골라 여기에 한 줄 더합니다.
import {
  BookOpen,
  Citrus,
  Library,
  Mountain,
  Soup,
  Drama,
  Fish,
  Flower,
  Flower2,
  Footprints,
  Landmark,
  Music,
  Palette,
  Sparkles,
  Sprout,
  Store,
  Theater,
  Trophy,
  Waves,
  Wheat,
  type LucideIcon,
} from "lucide-react";
import type { FestivalIcon } from "@/lib/festivals";

export const FESTIVAL_ICONS: Record<FestivalIcon, LucideIcon> = {
  blossom: Flower2, // 벚꽃
  flower: Flower, // 유채꽃 · 수국
  wheat: Wheat, // 청보리 · 메밀
  sprout: Sprout, // 고사리
  waves: Waves, // 해변 · 바다 축제
  drama: Drama, // 설화 · 전통 공연
  music: Music, // 거리 공연
  landmark: Landmark, // 제주목 관아(옛 건물)
  sparkles: Sparkles, // 불꽃쇼 · 야경
  fish: Fish, // 부시리 · 자리돔
  citrus: Citrus, // 감귤
  store: Store, // 팝업(기간 한정 가게)
  palette: Palette, // 전시
  theater: Theater, // 공연
  trophy: Trophy, // 스포츠 대회
  book: BookOpen, // 서점 · 책방
  library: Library, // 도서관 · 복합문화공간
  mountain: Mountain, // 오름
  footprints: Footprints, // 올레길
  soup: Soup, // 향토음식
};
