// 특별한 제주 맨 위 여섯 칸 고르개(가로 스크롤). 고른 칸은 칩 전체가 그 칸 색.
// 주소(/special?section=…)로 고르므로 링크로 만듭니다(상세에서 「← 오일장」으로 돌아올 수 있게).
import Link from "next/link";
import { LOCAL_SECTIONS, type LocalSection } from "@/lib/api";
import { SPECIAL_TEXT } from "@/lib/brand";
import { sectionColor, sectionHref } from "@/lib/localPlaces";

type Props = { selected: LocalSection; counts: Record<LocalSection, number> | null };

export function SectionChips({ selected, counts }: Props) {
  return (
    <nav aria-label="칸 고르기" className="no-scrollbar -mx-4 flex gap-2 overflow-x-auto px-4 pb-1">
      {LOCAL_SECTIONS.map((section) => {
        const active = section === selected;
        const color = sectionColor(section);
        return (
          <Link
            key={section}
            href={sectionHref(section)}
            replace
            scroll={false}
            aria-current={active ? "page" : undefined}
            className={`flex shrink-0 items-center gap-1.5 rounded-pill border px-3.5 py-2 text-sm font-bold ${
              active ? "text-white" : "border-line bg-surface text-ink"
            }`}
            style={active ? { background: color, borderColor: color } : undefined}
          >
            {!active && <span className="h-2.5 w-2.5 rounded-pill" style={{ background: color }} aria-hidden="true" />}
            {SPECIAL_TEXT.sections[section]}
            {counts && <span className={active ? "text-white/80" : "text-muted"}>{counts[section]}</span>}
          </Link>
        );
      })}
    </nav>
  );
}
