"use client";

// 문화생활 상세: 사진 · 이름 · 기간 → 공식 정보 표 → 데이터 꿀팁 → AI 꿀팁(참고용) → 장소 안내.
// 자료는 useFestivalDetail 이 서버(GET /festivals/{id}, /ai-tips)에서 불러옵니다. 이 파일은 그리기만 합니다.
import Link from "next/link";
import { useParams } from "next/navigation";
import { AiTipsBox, DataTips } from "@/components/DetailTips";
import { FestivalPhoto } from "@/components/FestivalPhoto";
import { LoadState } from "@/components/LoadState";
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
        <Link href="/festivals" className="text-sm font-semibold text-secondary underline">
          {DETAIL_TEXT.back}
        </Link>
      </div>
    );
  }
  if (status !== "ready" || !detail) {
    return (
      <div className="space-y-4 pt-2">
        <Link href="/festivals" className="text-sm font-semibold text-secondary">
          {DETAIL_TEXT.back}
        </Link>
        <LoadState status={status === "ready" ? "loading" : status} onRetry={retry} />
      </div>
    );
  }

  const label = genreLabel(detail.genre);
  return (
    <article className="mx-auto max-w-3xl space-y-6 pt-2">
      <Link href={genreHref(detail.genre)} className="text-sm font-semibold text-secondary">
        ← {label} 목록
      </Link>

      <header className="space-y-3">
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
        <p className="text-sm font-semibold text-secondary">
          {label} · {periodLabel(detail)}
        </p>
        <h1 className="text-2xl font-extrabold md:text-3xl">{detail.name}</h1>
        <p className="text-muted">
          {detail.region} · {detail.place}
        </p>
      </header>

      <section aria-label={DETAIL_TEXT.infoHeading} className="space-y-3">
        <h2 className="font-bold">{DETAIL_TEXT.infoHeading}</h2>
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
            className="inline-block rounded-pill bg-primary px-4 py-2 text-sm font-semibold text-white hover:bg-primary-dark"
          >
            {DETAIL_TEXT.officialLink}
          </a>
        )}
      </section>

      <DataTips tips={detail.tips} />
      <AiTipsBox ai={ai} status={aiStatus} />

      <section aria-label={DETAIL_TEXT.venueHeading} className="space-y-2">
        <h2 className="font-bold">{DETAIL_TEXT.venueHeading}</h2>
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
          className="inline-block text-sm font-semibold text-secondary underline"
        >
          {DETAIL_TEXT.mapLink}
        </a>
      </section>
    </article>
  );
}
