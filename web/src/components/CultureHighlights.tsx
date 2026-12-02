"use client";

// 홈 지도 바로 아래 "분야별로 보기": 전시·예술 ~ 팝업 아홉 버튼(3 × 3) → 고른 분야에서 지금 열린 · 곧 열릴 것
// → "전시·예술 23곳 전체 보기"(목록 화면을 그 분야로 걸러서 엶). 행사가 없는 칸도 버튼은 두고 안내 문구를 보여 줍니다.
// 고른 버튼은 이 상자 안에서만 쓰는 화면 상태라 여기서 들고 있습니다. 계산은 lib/culture.ts 에 있습니다.
import Image from "next/image";
import Link from "next/link";
import { useState } from "react";
import { FESTIVAL_ICONS } from "./festivalIcons";
import { GENRE_ICONS } from "./genreIcons";
import { countByGenre, cultureStatusText, upcomingByGenre } from "@/lib/culture";
import { detailHref, genreHref } from "@/lib/festivalMap";
import { genreLabel, GENRES, isOpenToday, type Festival, type FestivalGenre } from "@/lib/festivals";
import { FESTIVAL_TEXT } from "@/lib/brand";

const SHOW_COUNT = 6;

export function CultureHighlights({ festivals, today }: { festivals: Festival[]; today: string | null }) {
  const [genre, setGenre] = useState<FestivalGenre>("art");
  // 날짜를 아직 모르면(서버에서 그리는 중) 목록 대신 자리만 잡아 둡니다.
  const counts = today === null ? null : countByGenre(festivals, today);
  const items = today === null ? [] : upcomingByGenre(festivals, genre, today);
  const label = genreLabel(genre);

  return (
    <div className="space-y-3 pt-2">
      <h3 className="font-bold">{FESTIVAL_TEXT.kindHeading}</h3>

      {/* 아홉 버튼(휴대폰 3 × 3, 넓은 화면 한 줄). 누르면 아래 목록이 그 분야로 바뀝니다. */}
      <div className="grid grid-cols-3 gap-1.5 sm:gap-2 lg:grid-cols-9" role="group" aria-label="분야 고르기">
        {GENRES.map(({ genre: g, label: text }) => {
          const Icon = GENRE_ICONS[g];
          const active = g === genre;
          return (
            <button
              key={g}
              type="button"
              aria-pressed={active}
              onClick={() => setGenre(g)}
              className={`flex flex-col items-center gap-1 rounded-card border px-1 py-3 text-sm font-bold transition-colors ${
                active ? "border-ink bg-ink text-white" : "border-line bg-surface text-ink hover:border-primary"
              }`}
            >
              <Icon size={22} strokeWidth={1.8} aria-hidden="true" />
              {text}
              {counts && <span className={`text-xs font-semibold ${active ? "text-white/80" : "text-muted"}`}>{counts[g]}</span>}
            </button>
          );
        })}
      </div>

      {today === null ? (
        <p role="status" className="text-sm text-muted">
          날짜를 확인하는 중이에요...
        </p>
      ) : items.length === 0 ? (
        <p className="rounded-card border border-dashed border-line bg-surface p-4 text-sm text-muted">
          {counts?.[genre] === 0 ? FESTIVAL_TEXT.genreNone(label) : FESTIVAL_TEXT.kindEmpty(label)}
        </p>
      ) : (
        <ul className="grid grid-cols-1 gap-3 sm:grid-cols-2">
          {items.slice(0, SHOW_COUNT).map((item) => {
            const open = item.dates ? isOpenToday(item, today) : false; // 열린 곳은 감귤색, 곧 열릴 곳은 바다색
            const Icon = FESTIVAL_ICONS[item.icon];
            return (
              <li key={item.id}>
                {/* 누르면 상세(공식 정보 · 꿀팁)로 */}
                <Link
                  href={detailHref(item.id)}
                  className="flex items-start gap-3 rounded-card border border-line bg-surface p-4 hover:border-primary"
                >
                {/* 포스터가 있으면 작은 포스터, 없으면 분야 그림 */}
                {item.image ? (
                  <span className="relative h-16 w-12 shrink-0 overflow-hidden rounded-[8px] bg-sand">
                    <Image src={item.image.src} alt={item.image.alt} fill unoptimized sizes="48px" className="object-cover" />
                  </span>
                ) : (
                  <span className={`rounded-[8px] p-2 text-white ${open ? "bg-primary" : "bg-secondary"}`} aria-hidden="true">
                    <Icon size={18} />
                  </span>
                )}
                <div className="min-w-0 flex-1 space-y-0.5">
                  <p className={`text-xs font-bold ${open ? "text-primary" : "text-secondary"}`}>
                    {cultureStatusText(item, today)}
                  </p>
                  <p className="truncate font-bold">{item.name}</p>
                  <p className="truncate text-sm text-muted">
                    {item.region} · {item.place}
                  </p>
                  {item.highlights.length > 0 && <p className="line-clamp-1 text-sm">{item.highlights.join(" · ")}</p>}
                </div>
                </Link>
              </li>
            );
          })}
        </ul>
      )}

      {/* 모아 둔 행사가 하나도 없는 칸은 "0곳 전체 보기" 대신 링크를 숨깁니다 */}
      {counts?.[genre] !== 0 && (
        <Link href={genreHref(genre)} className="inline-block text-sm font-semibold text-secondary underline">
          {counts ? `${label} ${counts[genre]}곳 전체 보기` : `${label} 전체 보기`}
        </Link>
      )}
    </div>
  );
}
