// 분야 아홉 칸 버튼(3 × 3): 전시·예술 ~ 팝업. 아이콘 · 이름 · 개수를 보여 주고, 누르면 그 분야를 고릅니다.
// 첫 화면 "분야별로 보기"에 씁니다. 고른 값은 받은 그대로 그리고, 바뀌면 알려 주기만 합니다.
import { GENRE_ICONS } from "./genreIcons";
import { GENRES, type FestivalGenre } from "@/lib/festivals";

type Props = {
  /** 칸마다 개수(날짜를 아직 모르면 null → 숫자 없이) */
  counts: Record<FestivalGenre, number> | null;
  /** 지금 고른 분야(없으면 null) */
  selected: FestivalGenre | null;
  onSelect: (genre: FestivalGenre) => void;
};

export function GenreGrid({ counts, selected, onSelect }: Props) {
  return (
    <div className="grid grid-cols-3 gap-2" role="group" aria-label="분야 고르기">
      {GENRES.map(({ genre, label, hint }) => {
        const Icon = GENRE_ICONS[genre];
        const active = genre === selected;
        const count = counts?.[genre];
        return (
          <button
            key={genre}
            type="button"
            aria-pressed={active}
            onClick={() => onSelect(genre)}
            // 칸 색 = 그 분야의 지도 핀 색(globals.css 의 --genre-*). 고르면 칸 전체가 그 색으로 칠해집니다.
            style={active ? { background: `var(--genre-${genre})`, borderColor: `var(--genre-${genre})` } : undefined}
            className={`flex flex-col items-center gap-1 rounded-card border px-1 py-3 text-center text-sm font-bold transition-colors sm:py-4 ${
              active ? "text-white" : "border-line bg-surface text-ink hover:border-primary"
            }`}
          >
            <Icon
              size={24}
              strokeWidth={1.8}
              aria-hidden="true"
              style={active ? undefined : { color: `var(--genre-${genre})` }}
              className={active ? "text-white" : undefined}
            />
            {label}
            {/* 작은 설명은 넓은 화면에서만(휴대폰 3칸에는 자리가 좁음) */}
            <span className={`hidden text-xs font-normal sm:block ${active ? "text-white/70" : "text-muted"}`}>{hint}</span>
            {count !== undefined && (
              <span className={`text-xs font-semibold ${active ? "text-white/80" : count === 0 ? "text-line" : "text-muted"}`}>
                {count}
              </span>
            )}
          </button>
        );
      })}
    </div>
  );
}
