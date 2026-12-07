"use client";

// 문화생활 상세: 분야 색 띠 → 사진 · 이름 · 기간 · 하트(나만의 리스트) → 공식 정보 표 → 데이터 꿀팁 → AI 꿀팁(참고용) → 장소 안내 → 방문 후기.
// 강조색(띠 · 제목 줄 · 버튼 · 링크)은 모두 그 행사의 분야 색(--genre-*)입니다. 문화생활 탭의 카드와 같은 색으로 이어 보이게 합니다.
// 자료는 useFestivalDetail 이 서버(GET /festivals/{id}, /ai-tips)에서 불러옵니다. 이 파일은 그리기만 합니다.
import Link from "next/link";
import { useParams } from "next/navigation";
import type { CSSProperties } from "react";
import { AiTipsBox, DataTips } from "@/components/DetailTips";
import { FavoriteButton } from "@/components/FavoriteButton";
import { FestivalPhoto } from "@/components/FestivalPhoto";
import { LoadState } from "@/components/LoadState";
import { ReviewSection } from "@/components/ReviewSection";
import { useFestivalDetail } from "@/hooks/useFestivalDetail";
import { DETAIL_TEXT } from "@/lib/brand";
import { genreHref, osmHref } from "@/lib/festivalMap";
import { genreLabel, isPoster, periodLabel, photoSource } from "@/lib/festivals";

export default function FestivalDetailPage() {
  const { id } = useParams<{ id: string }>();
  const { detail, status, ai, aiStatus, retry } = useFestivalDetail(id);

  if (status === "notfound") {
    return (
      <div className="space-y-4 py-8 text-center">
        <p className="font-semibold">{DETAIL_TEXT.notFound}</p>
        <Link href="/" className="text-sm font-semibold text-secondary underline">
          {DETAIL_TEXT.back}
        </Link>
      </div>
    );
  }
  if (status !== "ready" || !detail) {
    return (
      <div className="space-y-4 pt-2">
        <Link href="/" className="text-sm font-semibold text-secondary">
          {DETAIL_TEXT.back}
        </Link>
        <LoadState status={status === "ready" ? "loading" : status} onRetry={retry} />
      </div>
    );
  }

  const label = genreLabel(detail.genre);
  const color = `var(--genre-${detail.genre})`;
  // --accent 하나만 바꾸면 이 화면의 강조색이 모두 분야 색으로 바뀝니다(text-(--accent) 등).
  const accent = { "--accent": color } as CSSProperties;
  return (
    <article className="mx-auto max-w-3xl space-y-6 pt-2" style={accent}>
      <Link href={genreHref(detail.genre)} className="text-sm font-bold text-(--accent)">
        ← {label} {DETAIL_TEXT.backToDeck}
      </Link>

      <header className="space-y-3">
        <div className="rounded-card px-4 py-2 text-sm font-bold text-white" style={{ background: color }}>
          {label} · {periodLabel(detail)}
        </div>
        <FestivalPhoto festival={detail} />
        {detail.image && (
          <p className="text-[11px] text-muted">
            {isPoster(detail) ? "포스터" : "사진"}{" "}
            <a href={detail.image.page} target="_blank" rel="noreferrer" className="underline">
              {photoSource(detail.image)}
            </a>{" "}
            · {detail.image.license}
          </p>
        )}
        <div className="flex items-start justify-between gap-3">
          <h1 className="text-2xl font-extrabold md:text-3xl">{detail.name}</h1>
          <FavoriteButton id={detail.id} name={detail.name} color={color} withText />
        </div>
        <p className="text-muted">
          {detail.region} · {detail.place}
        </p>
      </header>

      <section aria-label={DETAIL_TEXT.infoHeading} className="space-y-3">
        <h2 className="border-l-4 border-(--accent) pl-2 font-bold">{DETAIL_TEXT.infoHeading}</h2>
        <dl className="divide-y divide-line rounded-card border border-line bg-surface">
          {detail.info.map((item) => (
            <div key={item.label} className="grid grid-cols-[5rem_1fr] gap-3 px-4 py-3 text-sm">
              <dt className="font-semibold text-muted">{item.label}</dt>
              <dd className="break-words">{item.value}</dd>
            </div>
          ))}
        </dl>
        {detail.homepage && (
          <a
            href={detail.homepage}
            target="_blank"
            rel="noreferrer"
            className="inline-block rounded-pill bg-(--accent) px-4 py-2 text-sm font-semibold text-white hover:opacity-90"
          >
            {DETAIL_TEXT.officialLink}
          </a>
        )}
      </section>

      <DataTips tips={detail.tips} />
      <AiTipsBox ai={ai} status={aiStatus} />

      <section aria-label={DETAIL_TEXT.venueHeading} className="space-y-2">
        <h2 className="border-l-4 border-(--accent) pl-2 font-bold">{DETAIL_TEXT.venueHeading}</h2>
        {detail.venue ? (
          <div className="space-y-1 text-sm">
            <p className="font-semibold">
              {detail.venue.name} · {detail.venue.address}
            </p>
            <ul className="list-disc space-y-0.5 pl-5 text-muted">
              {detail.venue.notes.map((note) => (
                <li key={note}>{note}</li>
              ))}
            </ul>
            <p className="text-xs text-muted">
              {DETAIL_TEXT.venueNote}{" "}
              <a href={detail.venue.page} target="_blank" rel="noreferrer" className="underline">
                찾아오시는 길
              </a>
            </p>
          </div>
        ) : (
          <p className="text-sm text-muted">{detail.place}</p>
        )}
        <a
          href={osmHref(detail.lat, detail.lng)}
          target="_blank"
          rel="noreferrer"
          className="inline-block text-sm font-semibold text-(--accent) underline"
        >
          {DETAIL_TEXT.mapLink}
        </a>
      </section>

      <ReviewSection kind="festival" placeId={detail.id} />
    </article>
  );
}
