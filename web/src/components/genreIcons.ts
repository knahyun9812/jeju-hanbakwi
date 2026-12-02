// 분야 아홉 칸(lib/festivals.ts 의 GENRES) → 아이콘(lucide). 홈 "분야별로 보기"와 문화생활 목차가 함께 씁니다.
import { BookOpen, Clapperboard, Landmark, Music, Palette, PartyPopper, Scissors, Store, Trees, type LucideIcon } from "lucide-react";
import type { FestivalGenre } from "@/lib/festivals";

export const GENRE_ICONS: Record<FestivalGenre, LucideIcon> = {
  art: Palette,
  music: Music,
  film: Clapperboard,
  festival: PartyPopper,
  hobby: Scissors, // 공예 · 만들기
  space: BookOpen, // 서점 · 복합문화공간
  nature: Trees,
  heritage: Landmark, // 옛 건물 · 향토문화
  popup: Store,
};
