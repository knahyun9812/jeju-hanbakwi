// 문화생활 탭 · 나만의 리스트의 큰 카드 한 장: 분야 색 띠(분야 · 지금 상태) → 사진 → 이름 + 하트 · 장소 · 기간 → 한 줄 소개 → 자세히 보기.
// 카드 테두리 · 띠 · 글자 강조를 모두 분야 색(--genre-*)으로 맞춥니다. 사진 · 이름을 누르면 상세로 갑니다.
import Link from "next/link";
import { ArrowRight } from "lucide-react";
import { FavoriteButton } from "./FavoriteButton";
import { FestivalPhoto } from "./FestivalPhoto";
import { detailHref } from "@/lib/festivalMap";
import { cardBadge, genreLabel, periodLabel, type Festival } from "@/lib/festivals";
import { CULTURE_TEXT } from "@/lib/brand";

export function DeckCard({ festival, today }: { festival: Festival; today: string | null }) {
  const color = `var(--genre-${festival.genre})`;
  const href = detailHref(festival.id);
  return (
    <article
      className="flex h-full flex-col overflow-hidden rounded-card border-2 bg-surface shadow-sm"
      style={{ borderColor: color }}
    >
      <div
        className="flex items-center justify-between gap-2 px-4 py-2 text-xs font-bold text-white"
        style={{ background: color }}
      >
        <span>{genreLabel(festival.genre)}</span>
        <span className="truncate">{cardBadge(festival, today) ?? periodLabel(festival)}</span>
      </div>
      <Link href={href} className="block p-3 pb-0" aria-label={`${festival.name} 자세히 보기`}>
        <FestivalPhoto festival={festival} />
      </Link>
      <div className="flex flex-1 flex-col gap-1 p-4">
        <div className="flex items-start justify-between gap-2">
          <h3 className="line-clamp-2 text-lg font-extrabold leading-snug">
            <Link href={href}>{festival.name}</Link>
          </h3>
          <FavoriteButton id={festival.id} name={festival.name} color={color} />
        </div>
        <p className="truncate text-sm text-muted">
          {festival.region} · {festival.place}
        </p>
        <p className="text-sm font-bold" style={{ color }}>
          {periodLabel(festival)}
        </p>
        <p className="line-clamp-3 text-sm">{festival.summary}</p>
        <Link href={href} className="mt-auto inline-flex items-center gap-1 pt-2 text-sm font-bold" style={{ color }}>
          {CULTURE_TEXT.detail}
          <ArrowRight size={14} aria-hidden="true" />
        </Link>
      </div>
    </article>
  );
}
