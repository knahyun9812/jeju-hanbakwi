// 문화생활 카드: 사진 → 이름 · 기간 → 장소 → 한 줄 소개 → 즐길 거리(전시 · 공연은 관람 안내) → 개최 기록 · 공식 안내 · 사진 출처.
// 사진이 없거나 못 불러오면 FestivalPhoto 가 지도 핀과 같은 픽토그램(물고기, 가게…)으로 바꿔 그립니다.
import Link from "next/link";
import { FestivalPhoto } from "./FestivalPhoto";
import { detailHref } from "@/lib/festivalMap";
import { cardBadge, isDated, isPoster, kindLabel, lastHeldLabel, periodLabel, photoSource, type Festival } from "@/lib/festivals";

export function FestivalCard({ festival, today }: { festival: Festival; today: string | null }) {
  const note = cardBadge(festival, today);
  const held = lastHeldLabel(festival);
  return (
    <article className="space-y-2.5">
      {/* 사진 · 이름을 누르면 상세(공식 정보 · 꿀팁)로 갑니다 */}
      <Link href={detailHref(festival.id)} className="relative block" aria-label={`${festival.name} 자세히 보기`}>
        <FestivalPhoto festival={festival} />
        {note && (
          <span className="absolute left-3 top-3 rounded-pill bg-surface px-3 py-1 text-xs font-bold shadow-sm">
            {note}
          </span>
        )}
        {/* 팝업 · 전시 · 공연은 해마다 열리는 축제와 다르다는 것을 한눈에 보이게 오른쪽 위에 분야를 표시합니다. */}
        {(isDated(festival) || festival.kind === "sport" || festival.kind === "space") && (
          <span className="absolute right-3 top-3 rounded-pill bg-ink px-3 py-1 text-xs font-bold text-white">
            {kindLabel(festival.kind)}
          </span>
        )}
      </Link>
      <div className="space-y-0.5">
        <div className="flex items-center justify-between gap-2 text-sm">
          <h3 className="truncate font-bold">
            <Link href={detailHref(festival.id)} className="hover:underline">
              {festival.name}
            </Link>
          </h3>
          <span className="shrink-0 text-xs font-semibold text-secondary">{periodLabel(festival)}</span>
        </div>
        <p className="text-sm text-muted">
          {festival.region} · {festival.place}
        </p>
        <p className="line-clamp-2 text-sm">{festival.summary}</p>
        {festival.highlights.length > 0 && (
          <p className="pt-1 text-sm">
            {/* 전시 · 공연의 highlights 는 시간 · 요금이라 "관람 안내"로 부릅니다. */}
            <span className="font-semibold">{festival.kind === "exhibition" || festival.kind === "performance" ? "관람 안내" : festival.kind === "space" ? "이용 안내" : "즐길 거리"}</span>{" "}
            <span className="text-muted">{festival.highlights.join(" · ")}</span>
          </p>
        )}
        {(held || festival.homepage) && (
          <p className="text-xs text-muted">
            {held && <span>{held} (공공데이터)</span>}
            {held && festival.homepage && " · "}
            {festival.homepage && (
              <a href={festival.homepage} target="_blank" rel="noreferrer" className="font-semibold text-secondary underline">
                공식 안내
              </a>
            )}
          </p>
        )}
        {festival.image && (
          <p className="text-[11px] text-muted">
            {isPoster(festival) ? "포스터" : "사진"}{" "}
            <a href={festival.image.page} target="_blank" rel="noreferrer" className="underline">
              {photoSource(festival.image)}
            </a>{" "}
            · {festival.image.license}
          </p>
        )}
      </div>
    </article>
  );
}
