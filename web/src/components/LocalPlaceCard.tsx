"use client";

// 특별한 제주 카드 한 장: 칸 색 아이콘 · 이름 · 주소 · 하트 → 한 줄(오일장은 장날 · 다음 장날) → 태그.
// 이름을 누르면 상세(/special/…)로 갑니다. 카드 전체가 눌리게 하되 하트는 따로 눌리도록 링크를 이름에만 겁니다.
// 칸마다 다른 것은 lib/localPlaces.ts 의 계산으로 받아 그리기만 합니다.
import Link from "next/link";
import type { CSSProperties } from "react";
import type { LocalPlace } from "@/lib/api";
import { FavoriteButton } from "./FavoriteButton";
import { FESTIVAL_ICONS } from "./festivalIcons";
import { isOpenToday, localDetailHref, placeLine, sectionColor } from "@/lib/localPlaces";

export function LocalPlaceCard({ place, today }: { place: LocalPlace; today: string | null }) {
  const Icon = FESTIVAL_ICONS[place.icon];
  const color = sectionColor(place.section);
  const openToday = isOpenToday(place, today);
  return (
    <article className="relative flex h-full flex-col gap-2 rounded-card border border-line bg-surface p-4 hover:border-(--accent)" style={{ "--accent": color } as CSSProperties}>
      <div className="flex items-start gap-3">
        <span
          className="flex h-10 w-10 shrink-0 items-center justify-center rounded-pill text-white"
          style={{ background: color }}
          aria-hidden="true"
        >
          <Icon size={20} strokeWidth={2.2} />
        </span>
        <div className="min-w-0 flex-1">
          <h3 className="font-bold leading-snug">
            {/* after: 로 링크 영역을 카드 전체로 넓힙니다(하트는 z-10 으로 위에) */}
            <Link href={localDetailHref(place.id)} className="after:absolute after:inset-0 after:rounded-card">
              {place.name}
            </Link>
          </h3>
          <p className="text-xs text-muted">{place.address || place.region}</p>
        </div>
        <div className="relative z-10">
          <FavoriteButton id={place.id} name={place.name} color={color} />
        </div>
      </div>
      <p className={`text-sm ${openToday ? "font-bold" : ""}`} style={openToday ? { color } : undefined}>
        {placeLine(place, today)}
      </p>
      {place.tags.length > 0 && (
        <ul className="mt-auto flex flex-wrap gap-1.5" aria-label="특징">
          {place.tags.map((tag) => (
            <li key={tag} className="rounded-pill bg-sky px-2 py-0.5 text-xs font-semibold text-secondary">
              {tag}
            </li>
          ))}
        </ul>
      )}
    </article>
  );
}
