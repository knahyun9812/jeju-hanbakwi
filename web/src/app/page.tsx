"use client";

// 홈: 표지(제주에서 보내는 특별한 순간 + 하늘 그림) → 어디로 · 무엇을 · 언제 + 날씨 → 지도(고른 조건대로 핀) → 분야 아홉 칸(3 × 3).
// 3 × 3 칸을 누르면 지도가 그 분야로 걸러지고, 아래 버튼으로 문화생활 탭(/culture)에서 그 분야 카드를 넘겨 봅니다.
// 카드 목록은 홈에 두지 않습니다(문화생활 탭 · 나만의 리스트 탭이 맡음).
// 주소의 ?genre=art 처럼 분야를 받아 처음부터 그 분야만 지도에 보여 줍니다(예전 /festivals 주소).
// 예전 주소 ?kind=exhibition 도 받아서 새 칸(전시·예술)으로 옮깁니다.
import { Suspense } from "react";
import Link from "next/link";
import { useSearchParams } from "next/navigation";
import { ArrowRight, Camera, Citrus, PartyPopper } from "lucide-react";
import { CoverGround, CoverPerson, CoverSky } from "@/components/CoverScene";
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
      {/* 화면 전체를 하나의 세상처럼: 맨 위 하늘(해 · 구름 · 팡파레) → 가운데 지도 → 3 × 3 옆 걷는 사람 → 맨 아래 땅(오름 · 길).
          표지: 감귤색 가는 선 · 큰 한글 제목(두 줄) · 소개 두 줄. 뒤 오른쪽 위에 하늘 그림이 옅게 깔립니다.
          영문 이름 JEJU MOMENT 는 머리줄 로고에만 둡니다. */}
      <section className="relative pb-6 pt-6 md:pb-10 md:pt-10">
        <CoverSky className="pointer-events-none absolute -right-4 -top-2 w-[85%] md:right-0 md:w-[560px] md:max-w-[55%]" />
        <div className="relative max-w-2xl space-y-5">
          {/* 감귤색 선 옆에 체험 카메라: 제목 「제주」의 왼쪽 위. 글자에 붙여 두어 화면 폭이 바뀌어도 겹치지 않습니다. */}
          <span className="flex items-center gap-2" aria-hidden="true">
            <span className="block h-0.5 w-12 bg-primary" />
            <Camera size={24} color="var(--genre-hobby)" />
          </span>
          <h1 className="text-[2.6rem] font-black leading-[1.1] tracking-[-0.04em] md:text-7xl">
            {FESTIVAL_TEXT.coverLines.map((line, i) => (
              <span key={line} className="block">
                {line}
                {/* 마지막 줄 「순간」 오른쪽에 축제 팡파레(꾸밈이라 낭독기는 건너뜀) */}
                {i === FESTIVAL_TEXT.coverLines.length - 1 && (
                  <span className="cover-scene ml-2 inline-block align-top" aria-hidden="true">
                    <PartyPopper className="cover-pop h-[0.7em] w-[0.7em]" color="var(--genre-festival)" />
                  </span>
                )}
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

      {/* 오늘 날씨는 표지 바로 아래(하늘 그림과 이어짐) */}
      <WeatherLine weather={weather} today={explorer.today} />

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
      {/* 3 × 3 오른쪽에 「특별한 제주」 칸과 걷는 사람(분야를 고르는 사람)이 3 × 3 높이만큼 나란히 섭니다. */}
      <section aria-label={FESTIVAL_TEXT.kindHeading} className="space-y-3">
        <h2 className="text-lg font-bold">{FESTIVAL_TEXT.kindHeading}</h2>
        <div className="flex gap-3 md:gap-6">
          <div className="min-w-0 flex-1">
            <GenreGrid
              counts={explorer.genreCounts}
              selected={picked}
              onSelect={(g) => explorer.setCategory(g === picked ? "전체" : genreLabel(g))}
            />
          </div>
          {/* 오른쪽 칸: 맨 위에 「특별한 제주」로 가는 칸(3 × 3 한 칸과 같은 모양, 주황 바탕 · 귤), 그 아래에 걷는 사람 */}
          <div className="flex w-[28%] shrink-0 flex-col gap-2 md:w-[30%]">
            <Link
              href="/special"
              aria-label={FESTIVAL_TEXT.specialTileAria}
              className="flex flex-col items-center gap-1 rounded-card border border-primary bg-primary px-1 py-3 text-center text-sm font-bold text-white sm:py-4"
            >
              <Citrus size={24} strokeWidth={1.8} aria-hidden="true" />
              {FESTIVAL_TEXT.specialTile}
              <span className="hidden text-xs font-normal text-white/70 sm:block">{FESTIVAL_TEXT.specialTileHint}</span>
              <ArrowRight size={14} aria-hidden="true" className="text-white/80" />
            </Link>
            <div className="relative min-h-0 flex-1">
              <CoverPerson className="pointer-events-none absolute inset-0 h-full w-full" />
            </div>
          </div>
        </div>
        <Link
          href={picked ? genreHref(picked) : "/culture"}
          className="flex items-center justify-center gap-2 rounded-pill px-5 py-3 text-sm font-bold text-white"
          style={{ background: picked ? `var(--genre-${picked})` : "var(--color-ink)" }}
        >
          {FESTIVAL_TEXT.deckLink(picked ? genreLabel(picked) : null)}
          <ArrowRight size={16} aria-hidden="true" />
        </Link>
      </section>

      {/* 맨 아래 땅: 오름 · 길 · 나무 · 팝업 가게. 양옆 여백까지 꽉 채우고, 땅 색은 globals.css 에서 바닥글 끝까지 잇습니다. */}
      <CoverGround className="pointer-events-none -mx-4 block h-auto w-[calc(100%+2rem)] md:h-48" />
    </div>
  );
}
