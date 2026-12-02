"use client";

// 첫 화면(= 제주 문화생활 화면): 표지(JEJU MOMENT) → 어디로 · 무엇을 · 언제 + 날씨 → 지도(고른 조건대로 핀) → 분야 아홉 칸(3 × 3)
// → 성격 줄(꽃 · 바다 …) → 카드 그리드(곧 열리는 순, 끝난 것 빼고) → 특산품 줄.
// 숙소 예약 사이트의 배치(검색바 · 아이콘 분류 줄 · 큰 카드 그리드)만 참고했고, 색·문구는 우리 것입니다.
// 주소의 ?genre=art 처럼 분야를 받아 처음부터 그 분야만 보여 줍니다(지도 핀 · 상세의 "분야별 전체 보기").
// 예전 주소 ?kind=exhibition 도 받아서 새 칸(전시·예술)으로 옮깁니다.
import { Suspense } from "react";
import { useSearchParams } from "next/navigation";
import { FestivalCard } from "@/components/FestivalCard";
import { FestivalCategoryBar } from "@/components/FestivalCategoryBar";
import { CultureMap } from "@/components/CultureMap";
import { GenreGrid } from "@/components/GenreGrid";
import { FestivalSearchPanel } from "@/components/FestivalSearchPanel";
import { InfoSiteLinks } from "@/components/InfoSiteLinks";
import { LoadState } from "@/components/LoadState";
import { RainNotice } from "@/components/RainNotice";
import { WeatherLine } from "@/components/WeatherLine";
import { WhenBar } from "@/components/WhenBar";
import { useWeather } from "@/hooks/useWeather";
import { parseWhen, type When } from "@/lib/when";
import { SpecialtyRow } from "@/components/SpecialtyRow";
import { useFestivalExplorer } from "@/hooks/useFestivalExplorer";
import { genreLabel, KIND_GENRE, KIND_LABELS, parseGenre, SPECIALTIES, type FestivalGenre } from "@/lib/festivals";
import { FESTIVAL_TEXT, WHEN_TEXT } from "@/lib/brand";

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

  return (
    <div className="space-y-8">
      {/* 표지: 큰 영문 제목 · 가는 선 · 한 줄 (잡지 표지처럼 여백을 넉넉히) */}
      <section className="space-y-5 pt-6 md:pt-10">
        <h1 className="text-[3.25rem] font-black leading-[0.9] tracking-[-0.04em] md:text-8xl">
          {FESTIVAL_TEXT.coverTitle.split(" ").map((word) => (
            <span key={word} className="block">
              {word}
            </span>
          ))}
        </h1>
        <div className="flex items-center gap-3">
          <span className="h-px w-10 bg-primary" aria-hidden="true" />
          <p className="text-lg font-semibold md:text-xl">{FESTIVAL_TEXT.coverSubtitle}</p>
        </div>
        <p className="max-w-xl text-sm text-muted md:text-base">{FESTIVAL_TEXT.description}</p>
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

      {/* 분야 아홉 칸(3 × 3): 누르면 지도와 아래 목록이 그 분야로, 한 번 더 누르면 전체로 */}
      <section aria-label={FESTIVAL_TEXT.kindHeading} className="space-y-3">
        <h2 className="text-lg font-bold">{FESTIVAL_TEXT.kindHeading}</h2>
        <GenreGrid
          counts={explorer.genreCounts}
          selected={filter.genre ?? null}
          onSelect={(g) => explorer.setCategory(g === filter.genre ? "전체" : genreLabel(g))}
        />
      </section>

      <FestivalCategoryBar selected={explorer.category} onSelect={explorer.setCategory} />

      <section aria-label="문화생활 목록" className="space-y-4">
        <h2 className="text-lg font-bold">
          {FESTIVAL_TEXT.listTitle(explorer.category === "전체" ? null : explorer.category, filter.month, explorer.whenText)}{" "}
          {status === "ready" && <span className="text-muted">{festivals.length}곳</span>}
        </h2>

        {explorer.days && <p className="text-xs text-muted">{WHEN_TEXT.festivalNote}</p>}
        {status !== "ready" ? (
          <LoadState status={status} onRetry={explorer.retry} />
        ) : festivals.length === 0 ? (
          <div className="space-y-3 rounded-card border border-dashed border-line bg-surface p-8 text-center">
            <p className="font-semibold">
              {/* 고른 분야에 모은 행사가 아예 없으면(문화공간 등) 조건 탓이 아니라고 알려 줍니다 */}
              {explorer.filter.genre && explorer.genreCounts?.[explorer.filter.genre] === 0
                ? FESTIVAL_TEXT.genreNone(explorer.category)
                : FESTIVAL_TEXT.empty}
            </p>
            <button
              type="button"
              onClick={explorer.reset}
              className="rounded-pill border border-line px-4 py-2 text-sm font-semibold hover:border-primary"
            >
              조건 지우기
            </button>
          </div>
        ) : (
          <div className="grid grid-cols-1 gap-x-6 gap-y-8 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
            {festivals.map((festival) => (
              <FestivalCard key={festival.id} festival={festival} today={explorer.today} />
            ))}
          </div>
        )}
      </section>

      <section aria-label="특산품" className="space-y-3">
        <h2 className="text-lg font-bold">{FESTIVAL_TEXT.specialtyHeading}</h2>
        <SpecialtyRow items={SPECIALTIES} festivals={explorer.allFestivals} />
      </section>

      <InfoSiteLinks />

      <p className="text-xs text-muted">{FESTIVAL_TEXT.notice}</p>
    </div>
  );
}
