// 분야 아홉 칸(lib/festivals.ts 의 GENRES) → 아이콘(lucide). 첫 화면 "분야별로 보기"에 씁니다.
import { BookOpen, Camera, Clapperboard, Landmark, Music, Palette, PartyPopper, Store, Trees, type LucideIcon } from "lucide-react";
import type { FestivalGenre } from "@/lib/festivals";

export const GENRE_ICONS: Record<FestivalGenre, LucideIcon> = {
  art: Palette,
  music: Music,
  film: Clapperboard,
  festival: PartyPopper,
  hobby: Camera, // 체험 · 취미(홈 바탕 그림의 카메라와 같은 그림)
  space: BookOpen, // 서점 · 복합문화공간
  nature: Trees,
  heritage: Landmark, // 옛 건물 · 향토문화
  popup: Store,
};
