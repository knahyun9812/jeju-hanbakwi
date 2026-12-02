// 문화생활 탭 맨 위 분야 줄(가로 스크롤): 아홉 분야를 분야 색 점 · 이름 · 개수로. 고른 분야는 칸 전체가 그 색.
// 주소(/culture?genre=…)로 고르므로 링크로 만듭니다(뒤로 가기 · 공유가 그대로 됨).
import Link from "next/link";
import { genreHref } from "@/lib/festivalMap";
import { GENRES, type FestivalGenre } from "@/lib/festivals";

type Props = { selected: FestivalGenre; counts: Record<FestivalGenre, number> | null };

export function GenreTabs({ selected, counts }: Props) {
  return (
    <nav aria-label="분야 고르기" className="no-scrollbar -mx-4 flex gap-2 overflow-x-auto px-4 pb-1">
      {GENRES.map(({ genre, label }) => {
        const active = genre === selected;
        const color = `var(--genre-${genre})`;
        return (
          <Link
            key={genre}
            href={genreHref(genre)}
            replace
            scroll={false}
            aria-current={active ? "page" : undefined}
            className={`flex shrink-0 items-center gap-1.5 rounded-pill border px-3.5 py-2 text-sm font-bold ${
              active ? "text-white" : "border-line bg-surface text-ink"
            }`}
            style={active ? { background: color, borderColor: color } : undefined}
          >
            {!active && <span className="h-2.5 w-2.5 rounded-pill" style={{ background: color }} aria-hidden="true" />}
            {label}
            {counts && <span className={active ? "text-white/80" : "text-muted"}>{counts[genre]}</span>}
          </Link>
        );
      })}
    </nav>
  );
}
