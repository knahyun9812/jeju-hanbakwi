"use client";

// 홈: 표지(제주에서 보내는 특별한 순간 + 제주 거리 그림) → 어디로 · 무엇을 · 언제 + 날씨 → 지도(고른 조건대로 핀) → 분야 아홉 칸(3 × 3).
// 3 × 3 칸을 누르면 지도가 그 분야로 걸러지고, 아래 버튼으로 문화생활 탭(/culture)에서 그 분야 카드를 넘겨 봅니다.
// 카드 목록은 홈에 두지 않습니다(문화생활 탭 · 나만의 리스트 탭이 맡음).
// 주소의 ?genre=art 처럼 분야를 받아 처음부터 그 분야만 지도에 보여 줍니다(예전 /festivals 주소).
// 예전 주소 ?kind=exhibition 도 받아서 새 칸(전시·예술)으로 옮깁니다.
import { Suspense } from "react";
import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { ArrowRight } from "lucide-react";
import { CoverScene } from "@/components/CoverScene";
import { CultureMap } from "@/components/CultureMap";
import { GenreGrid } from "@/components/GenreGrid";
import { FestivalSearchPanel } from "@/components/FestivalSearchPanel";
import { LoadState } from "@/components/LoadState";
import { RainNotice } from "@/components/RainNotice";
import { WeatherLine } from "@/components/WeatherLine";
import { WhenBar } from "@/components/WhenBar";
import { useWeather } from "@/hooks/useWeather";
import { parseWhen, type When } from "@/lib/when";
import { useFestivalExplorer } from "@/hooks/useFestivalExplorer";
import { genreHref } from "@/lib/festivalMap";
import { genreLabel, KIND_GENRE, KIND_LABELS, parseGenre, type FestivalGenre } from "@/lib/festivals";
import { FESTIVAL_TEXT } from "@/lib/brand";

// useSearchParams 는 주소를 읽을 때까지 기다려야 해서 Suspense 안에서 씁니다(Next.js 규칙).
export default function HomePage() {
  return (
    <Suspense>
      <FestivalsFromUrl />
    </Suspense>
  );
}

function FestivalsFromUrl() {
  const params = useSearchParams();
  const oldKind = KIND_LABELS.find((k) => k.kind === params.get("kind"))?.kind;
  const genre = parseGenre(params.get("genre")) ?? (oldKind ? KIND_GENRE[oldKind] : null);
  const when = parseWhen(params.get("when"));
  const indoorOnly = params.get("indoor") === "1";
  // 주소가 바뀌어 다시 오면(key 가 바뀜) 거르는 조건을 주소대로 새로 시작합니다.
  return (
    <FestivalsView
      key={`${genre}-${when}-${indoorOnly}`}
      initialGenre={genre}
      initialWhen={when}
      initialIndoorOnly={indoorOnly}
    />
  );
}

type ViewProps = { initialGenre: FestivalGenre | null; initialWhen: When; initialIndoorOnly: boolean };

function FestivalsView({ initialGenre, initialWhen, initialIndoorOnly }: ViewProps) {
  const explorer = useFestivalExplorer({ genre: initialGenre, when: initialWhen, indoorOnly: initialIndoorOnly });
  const weather = useWeather();
  const { filter, festivals, currentMonth, status } = explorer;
  const picked = filter.genre ?? null;

  return (
    <div className="space-y-8">
      {/* 표지: 감귤색 가는 선 · 큰 한글 제목(두 줄) · 소개 두 줄. 뒤에는 제주 거리 그림이 바탕처럼 깔립니다.
          휴대폰은 글 아래로 그림이 이어지고(양옆 여백까지 꽉 채움), 넓은 화면은 오른쪽 뒤에 크게 깔립니다.
          영문 이름 JEJU MOMENT 는 머리줄 로고에만 둡니다. */}
      <section className="relative pb-64 pt-6 md:min-h-[440px] md:pb-10 md:pt-10">
        <CoverScene className="pointer-events-none absolute -inset-x-4 -bottom-4 w-[calc(100%+2rem)] md:left-auto md:right-0 md:w-[640px] md:max-w-[70%]" />
        <div className="relative max-w-2xl space-y-5">
          <span className="block h-0.5 w-12 bg-primary" aria-hidden="true" />
          <h1 className="text-[2.6rem] font-black leading-[1.1] tracking-[-0.04em] md:text-7xl">
            {FESTIVAL_TEXT.coverLines.map((line) => (
              <span key={line} className="block">
                {line}
              </span>
            ))}
          </h1>
          <p className="text-sm text-muted md:text-base">
            {FESTIVAL_TEXT.descriptionLines.map((line) => (
              <span key={line} className="block">
                {line}
              </span>
            ))}
          </p>
        </div>
      </section>

      <section className="space-y-4">
        <FestivalSearchPanel
          region={filter.region}
          keyword={filter.keyword}
          month={filter.month}
          currentMonth={currentMonth}
          onRegion={explorer.setRegion}
          onKeyword={explorer.setKeyword}
          onMonth={explorer.setMonth}
        />
      </section>

      <WhenBar
        when={filter.when ?? null}
        indoorOnly={filter.indoorOnly ?? false}
        today={explorer.today}
        onWhen={explorer.setWhen}
        onIndoorOnly={explorer.setIndoorOnly}
      />
      <WeatherLine weather={weather} today={explorer.today} />
      {/* 고른 날(언제든이면 오늘)에 비 소식이 있으면 실내만 보기를 권합니다 */}
      <RainNotice
        weather={weather}
        days={explorer.days ?? (explorer.today ? [explorer.today] : null)}
        indoorOnly={filter.indoorOnly ?? false}
        onIndoorOnly={explorer.setIndoorOnly}
      />

      {/* 지도: 위에서 고른 어디로 · 무엇을 · 언제 · 분야에 맞는 것만 핀으로 */}
      <section aria-label={FESTIVAL_TEXT.mapHeading}>
        {status !== "ready" ? (
          <LoadState status={status} onRetry={explorer.retry} />
        ) : (
          <CultureMap festivals={festivals} today={explorer.today} />
        )}
      </section>

      {/* 분야 아홉 칸(3 × 3): 누르면 지도가 그 분야로, 한 번 더 누르면 전체. 카드는 문화생활 탭에서 넘겨 봅니다. */}
      <section aria-label={FESTIVAL_TEXT.kindHeading} className="space-y-3">
        <h2 className="text-lg font-bold">{FESTIVAL_TEXT.kindHeading}</h2>
        <GenreGrid
          counts={explorer.genreCounts}
          selected={picked}
          onSelect={(g) => explorer.setCategory(g === picked ? "전체" : genreLabel(g))}
        />
        <Link
          href={picked ? genreHref(picked) : "/culture"}
          className="flex items-center justify-center gap-2 rounded-pill px-5 py-3 text-sm font-bold text-white"
          style={{ background: picked ? `var(--genre-${picked})` : "var(--color-ink)" }}
        >
          {FESTIVAL_TEXT.deckLink(picked ? genreLabel(picked) : null)}
          <ArrowRight size={16} aria-hidden="true" />
        </Link>
      </section>
    </div>
  );
}
