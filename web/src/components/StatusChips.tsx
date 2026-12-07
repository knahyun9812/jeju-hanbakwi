// 문화생활 탭의 상태 칩(진행 중 · 곧 시작 · 지난): 행사가 많은 달에도 지금 볼 수 있는 것부터 보이게 나눕니다.
// 고른 칩은 분야 색으로 칠해 위 분야 줄과 한 묶음으로 읽히게 했습니다.
import type { FestivalStatus } from "@/lib/api";
import { CULTURE_TEXT } from "@/lib/brand";

type Props = { selected: FestivalStatus; color: string; onSelect: (status: FestivalStatus) => void };

export function StatusChips({ selected, color, onSelect }: Props) {
  return (
    <div role="group" aria-label={CULTURE_TEXT.statusAria} className="flex gap-2">
      {CULTURE_TEXT.statuses.map(({ status, label }) => {
        const active = status === selected;
        return (
          <button
            key={status}
            type="button"
            aria-pressed={active}
            onClick={() => onSelect(status)}
            className={`rounded-pill border px-3.5 py-1.5 text-sm font-bold ${
              active ? "text-white" : "border-line bg-surface text-ink"
            }`}
            style={active ? { background: color, borderColor: color } : undefined}
          >
            {label}
          </button>
        );
      })}
    </div>
  );
}
