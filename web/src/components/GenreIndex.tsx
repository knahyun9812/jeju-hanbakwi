// 문화생활 화면 표지 아래 "목차": 01 전시·예술 ~ 09 팝업. 잡지 목차처럼 번호 · 이름 · 작은 설명 · 개수를 줄 세웁니다.
// 누르면 아래 목록이 그 분야로 걸러지고, 한 번 더 누르면 "전체"로 돌아갑니다.
import { GENRE_ICONS } from "./genreIcons";
import { GENRES, type FestivalGenre } from "@/lib/festivals";

type Props = {
  /** 칸마다 개수(날짜를 아직 모르면 null → 숫자 없이) */
  counts: Record<FestivalGenre, number> | null;
  /** 지금 고른 칸 이름("전시·예술" …, 분야가 아니면 다른 글) */
  selected: string;
  onSelect: (label: string) => void;
};

export function GenreIndex({ counts, selected, onSelect }: Props) {
  return (
    <ol className="grid grid-cols-1 border-t border-ink sm:grid-cols-3" aria-label="문화생활 목차">
      {GENRES.map(({ genre, label, hint }, i) => {
        const Icon = GENRE_ICONS[genre];
        const active = selected === label;
        const count = counts?.[genre];
        return (
          <li key={genre} className="border-b border-line sm:[&:nth-child(3n+2)]:border-x">
            <button
              type="button"
              aria-pressed={active}
              onClick={() => onSelect(active ? "전체" : label)}
              className={`group flex w-full items-center gap-3 px-1 py-3 text-left transition-colors sm:px-4 sm:py-4 ${
                active ? "bg-ink text-white" : "hover:bg-sand"
              }`}
            >
              <span className={`w-6 text-xs font-semibold tabular-nums ${active ? "text-white/70" : "text-muted"}`}>
                {String(i + 1).padStart(2, "0")}
              </span>
              <span className="min-w-0 flex-1">
                <span className="block font-bold">{label}</span>
                <span className={`block truncate text-xs ${active ? "text-white/70" : "text-muted"}`}>{hint}</span>
              </span>
              {count !== undefined && (
                <span className={`text-sm font-semibold tabular-nums ${active ? "text-white" : count === 0 ? "text-line" : "text-ink"}`}>
                  {count}
                </span>
              )}
              <Icon size={20} strokeWidth={1.6} aria-hidden="true" className={active ? "text-white" : "text-secondary"} />
            </button>
          </li>
        );
      })}
    </ol>
  );
}
