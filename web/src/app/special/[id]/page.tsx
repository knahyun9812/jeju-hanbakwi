"use client";

// 특별한 제주 상세: 「← 오일장」 → 칸 색 띠(칸 · 지역) → 이름 · 하트 → 한 줄(오일장은 장날 · 다음 장날) · 태그
// → 정보 표(장날 · 거리 · 높이 · 관람료 …, 서버가 칸마다 맞춰 줌) · 공식 안내 → 주소 · 지도에서 보기 → 방문 후기.
// 강조색은 그 칸 색(--local-*)입니다. 자료는 useLocalPlace 가 서버(GET /local/{id})에서 불러옵니다.
import Link from "next/link";
import { useParams } from "next/navigation";
import type { CSSProperties } from "react";
import { FavoriteButton } from "@/components/FavoriteButton";
import { LoadState } from "@/components/LoadState";
import { ReviewSection } from "@/components/ReviewSection";
import { useJejuToday } from "@/hooks/useJejuToday";
import { useLocalPlace } from "@/hooks/useLocalPlace";
import { SPECIAL_TEXT } from "@/lib/brand";
import { osmHref } from "@/lib/festivalMap";
import { isOpenToday, placeLine, sectionColor, sectionHref } from "@/lib/localPlaces";

export default function LocalPlaceDetailPage() {
  const { id } = useParams<{ id: string }>();
  const { place, status, retry } = useLocalPlace(id);
  const today = useJejuToday();

  if (status === "notfound") {
    return (
      <div className="space-y-4 py-8 text-center">
        <p className="font-semibold">{SPECIAL_TEXT.notFound}</p>
        <Link href="/special" className="text-sm font-semibold text-secondary underline">
          {SPECIAL_TEXT.back(SPECIAL_TEXT.title)}
        </Link>
      </div>
    );
  }
  if (status !== "ready" || !place) {
    return (
      <div className="space-y-4 pt-2">
        <Link href="/special" className="text-sm font-semibold text-secondary">
          {SPECIAL_TEXT.back(SPECIAL_TEXT.title)}
        </Link>
        <LoadState
          status={status === "ready" ? "loading" : status}
          onRetry={retry}
          loadingText={SPECIAL_TEXT.detailLoading}
          errorText={SPECIAL_TEXT.loadError}
        />
      </div>
    );
  }

  const label = SPECIAL_TEXT.sections[place.section];
  const color = sectionColor(place.section);
  // --accent 하나만 바꾸면 이 화면의 강조색이 모두 칸 색으로 바뀝니다(text-(--accent) 등).
  const accent = { "--accent": color } as CSSProperties;
  const line = placeLine(place, today);
  return (
    <article className="mx-auto max-w-3xl space-y-6 pt-2" style={accent}>
      <Link href={sectionHref(place.section)} className="text-sm font-bold text-(--accent)">
        {SPECIAL_TEXT.back(label)}
      </Link>

      <header className="space-y-3">
        <div className="rounded-card px-4 py-2 text-sm font-bold text-white" style={{ background: color }}>
          {label} · {place.region}
        </div>
        <div className="flex items-start justify-between gap-3">
          <h1 className="min-w-0 break-words text-2xl font-extrabold md:text-3xl">{place.name}</h1>
          <FavoriteButton id={place.id} name={place.name} color={color} withText />
        </div>
        <p className={isOpenToday(place, today) ? "font-bold text-(--accent)" : "text-muted"}>{line}</p>
        {/* 오일장은 한 줄이 장날이라 소개 글을 따로 보여 줍니다(올레길처럼 한 줄에 이미 들어 있으면 생략) */}
        {!line.includes(place.summary) && <p className="text-muted">{place.summary}</p>}
        {place.tags.length > 0 && (
          <ul className="flex flex-wrap gap-1.5" aria-label="특징">
            {place.tags.map((tag) => (
              <li key={tag} className="rounded-pill bg-sky px-2 py-0.5 text-xs font-semibold text-secondary">
                {tag}
              </li>
            ))}
          </ul>
        )}
      </header>

      {place.info.length > 0 && (
        <section aria-label={SPECIAL_TEXT.infoHeading} className="space-y-3">
          <h2 className="border-l-4 border-(--accent) pl-2 font-bold">{SPECIAL_TEXT.infoHeading}</h2>
          <dl className="divide-y divide-line rounded-card border border-line bg-surface">
            {place.info.map((item) => (
              <div key={item.label} className="grid grid-cols-[6rem_1fr] gap-3 px-4 py-3 text-sm">
                <dt className="font-semibold text-muted">{item.label}</dt>
                <dd className="break-words">{item.value}</dd>
              </div>
            ))}
          </dl>
        </section>
      )}

      <section className="space-y-2">
        <p className="text-sm">{place.address || place.region}</p>
        <div className="flex flex-wrap gap-3">
          <a
            href={osmHref(place.lat, place.lng)}
            target="_blank"
            rel="noreferrer"
            className="text-sm font-semibold text-(--accent) underline"
          >
            {SPECIAL_TEXT.mapLink}
          </a>
          {place.homepage && (
            <a
              href={place.homepage}
              target="_blank"
              rel="noreferrer"
              className="text-sm font-semibold text-(--accent) underline"
            >
              {SPECIAL_TEXT.homepage}
            </a>
          )}
        </div>
        <p className="text-xs text-muted">
          {place.source} · {SPECIAL_TEXT.notice}
        </p>
      </section>

      <ReviewSection kind="local" placeId={place.id} />
    </article>
  );
}
