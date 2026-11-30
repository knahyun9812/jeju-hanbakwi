// 아이콘 + 글자 분류 줄(가로 스크롤). 고른 칸은 아래 밑줄로 표시합니다.
// 무엇을 보여 줄지는 items 로 받아서, 다른 화면에서도 같은 모양으로 다시 쓸 수 있습니다.
import type { LucideIcon } from "lucide-react";

export type CategoryItem<T> = { label: string; value: T; Icon: LucideIcon };

export function IconCategoryBar<T>({
  items,
  selected,
  onSelect,
  ariaLabel,
}: {
  items: CategoryItem<T>[];
  selected: T;
  onSelect: (value: T) => void;
  ariaLabel: string;
}) {
  return (
    <div className="no-scrollbar -mx-4 flex gap-6 overflow-x-auto border-b border-line px-4" role="group" aria-label={ariaLabel}>
      {items.map(({ label, value, Icon }) => {
        const active = selected === value;
        return (
          <button
            key={label}
            type="button"
            aria-pressed={active}
            onClick={() => onSelect(value)}
            className={`flex shrink-0 flex-col items-center gap-1.5 border-b-2 pb-3 pt-1 text-xs font-semibold transition-colors ${
              active ? "border-ink text-ink" : "border-transparent text-muted hover:border-line hover:text-ink"
            }`}
          >
            <Icon size={24} strokeWidth={1.6} aria-hidden="true" />
            {label}
          </button>
        );
      })}
    </div>
  );
}
