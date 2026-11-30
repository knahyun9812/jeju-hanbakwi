// 축제 카드: 대체 그림(사진 자리) → 이름 · 열리는 달 → 장소 → 한 줄 소개 → 즐길 거리.
// 사진이 아직 없어서 docs/design.md 의 "대체 그림"(분류별 그라데이션 + 아이콘)을 씁니다.
import { Drama, Flower2, Gift, PartyPopper, Sunrise, WavesHorizontal } from "lucide-react";
import { monthsLabel, monthsUntil, type Festival } from "@/lib/festivals";

function Cover({ festival }: { festival: Festival }) {
  const { tags } = festival;
  // 바다 = 틸, 해돋이 = 차콜 바탕 + 주황 해, 그 밖 = 오렌지·모래
  const tone = tags.includes("바다")
    ? "from-secondary/25 to-secondary/5 text-secondary"
    : tags.includes("해돋이")
      ? "from-ink/80 to-primary/60 text-sand"
      : "from-primary/25 to-sand text-primary";
  const Icon = tags.includes("해돋이")
    ? Sunrise
    : tags.includes("꽃")
      ? Flower2
      : tags.includes("바다")
        ? WavesHorizontal
        : tags.includes("특산품")
          ? Gift
          : tags.includes("전통문화")
            ? Drama
            : PartyPopper;
  return (
    <div className={`flex aspect-[4/3] items-center justify-center rounded-card bg-linear-to-br ${tone}`}>
      <Icon size={44} strokeWidth={1.4} aria-hidden="true" />
    </div>
  );
}

/** 카드 위 작은 표시: 이번 달 · 다음 달이면 알려 주고, 그 밖엔 없음 */
function badge(festival: Festival, currentMonth: number | null): string | null {
  if (currentMonth === null) return null;
  const left = monthsUntil(festival, currentMonth);
  if (left === 0) return "이번 달 열려요";
  if (left === 1) return "다음 달 열려요";
  return null;
}

export function FestivalCard({ festival, currentMonth }: { festival: Festival; currentMonth: number | null }) {
  const note = badge(festival, currentMonth);
  return (
    <article className="space-y-2.5">
      <div className="relative">
        <Cover festival={festival} />
        {note && (
          <span className="absolute left-3 top-3 rounded-pill bg-surface px-3 py-1 text-xs font-bold shadow-sm">
            {note}
          </span>
        )}
      </div>
      <div className="space-y-0.5">
        <div className="flex items-center justify-between gap-2 text-sm">
          <h3 className="truncate font-bold">{festival.name}</h3>
          <span className="shrink-0 text-xs font-semibold text-secondary">{monthsLabel(festival)}</span>
        </div>
        <p className="text-sm text-muted">
          {festival.region} · {festival.place}
        </p>
        <p className="line-clamp-2 text-sm">{festival.summary}</p>
        <p className="pt-1 text-sm">
          <span className="font-semibold">즐길 거리</span>{" "}
          <span className="text-muted">{festival.highlights.join(" · ")}</span>
        </p>
      </div>
    </article>
  );
}
