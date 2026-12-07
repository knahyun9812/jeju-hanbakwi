"use client";

// 특별한 제주 탭: 늘 그 자리에 있는 제주다운 곳(오일장 · 오름 · 해수욕장 · 올레길 · 향토음식 · 신화와 박물관).
// 맨 위 여섯 칸 고르개 → (칸만의 띠) → 지도 한 장 + 카드 목록 → 자료 출처. 모든 칸이 같은 틀을 씁니다.
// 칸은 주소의 ?section= 으로 받습니다(상세의 「← 오일장」이 이 주소로 옴). 없으면 오일장.
// 카드 · 지도는 서버가 칸 · 거르개로 걸러 20곳씩 나눠 줍니다(GET /local). 「더 보기」로 이어 받고, 지도에는 받은 곳만 찍힙니다.
// 칩 숫자 · 오늘 서는 장은 전체(GET /local/all)로 셉니다.
import { Suspense, useState } from "react";
import { useSearchParams } from "next/navigation";
import { LoadMore } from "@/components/LoadMore";
import { LoadState } from "@/components/LoadState";
import { LocalMap } from "@/components/LocalMap";
import { LocalPlaceCard } from "@/components/LocalPlaceCard";
import { SectionChips } from "@/components/SectionChips";
import { useJejuToday } from "@/hooks/useJejuToday";
import { useLocalPlaces } from "@/hooks/useLocalPlaces";
import { usePagedList } from "@/hooks/usePagedList";
import { fetchLocalPage, localQueryKey, type LocalPlace, type LocalSection } from "@/lib/api";
import { SPECIAL_TEXT } from "@/lib/brand";
import { chip } from "@/components/ui";
import { countBySection, isBeachSeason, isOpenToday, parseSection, SECTION_FILTERS, sectionColor } from "@/lib/localPlaces";

// useSearchParams 는 주소를 읽을 때까지 기다려야 해서 Suspense 안에서 씁니다(Next.js 규칙).
export default function SpecialJejuPage() {
  return (
    <Suspense>
      <SpecialFromUrl />
    </Suspense>
  );
}

function SpecialFromUrl() {
  const section = parseSection(useSearchParams().get("section"));
  // 칸이 바뀌면(key) 거르개를 「전체」로 되돌립니다.
  return <SpecialView key={section} section={section} />;
}

function SpecialView({ section }: { section: LocalSection }) {
  const all = useLocalPlaces(); // 칩 숫자 · 오늘 서는 장
  const today = useJejuToday();
  const [filter, setFilter] = useState<string | null>(null);
  // 거르개를 바꾸면 key 가 달라져 받은 카드 · cursor 를 버리고 처음부터 받습니다.
  const query = { section, filter };
  const list = usePagedList(localQueryKey(query), (cursor, signal) => fetchLocalPage(query, cursor, signal));
  const { items: shown, status } = list;
  const filters = SECTION_FILTERS[section];
  const label = SPECIAL_TEXT.sections[section];

  return (
    <div className="space-y-6">
      <header className="space-y-1 pt-2">
        <h1 className="text-2xl font-black md:text-3xl">{SPECIAL_TEXT.title}</h1>
        <p className="text-sm text-muted">{SPECIAL_TEXT.hint}</p>
      </header>

      <SectionChips selected={section} counts={all.status === "ready" ? countBySection(all.places) : null} />

      <section aria-label={label} className="space-y-4">
        <h2 className="text-lg font-bold">
          {label} {status === "ready" && <span className="text-muted">{SPECIAL_TEXT.count(list.total)}</span>}
        </h2>
        {status !== "ready" ? (
          <LoadState status={status} onRetry={list.retry} loadingText={SPECIAL_TEXT.loading} errorText={SPECIAL_TEXT.loadError} />
        ) : (
          <>
            {section === "market" && all.status === "ready" && <MarketTodayBand markets={all.places.filter((p) => p.section === "market")} today={today} />}
            {section === "beach" && isBeachSeason(today) && (
              <p className="rounded-card px-4 py-3 text-sm font-bold text-white" style={{ background: sectionColor("beach") }}>
                {SPECIAL_TEXT.beachSeason}
              </p>
            )}
            {filters.length > 0 && (
              <div role="group" aria-label={SPECIAL_TEXT.filterLabel} className="no-scrollbar -mx-4 flex gap-2 overflow-x-auto px-4">
                {[{ key: null, label: SPECIAL_TEXT.all }, ...filters].map(({ key, label: text }) => (
                  <button
                    key={text}
                    type="button"
                    aria-pressed={filter === key}
                    onClick={() => setFilter(key)}
                    className={chip(filter === key)}
                  >
                    {text}
                  </button>
                ))}
              </div>
            )}
            {shown.length === 0 ? (
              <p className="rounded-card border border-dashed border-line bg-surface p-8 text-center font-semibold">
                {SPECIAL_TEXT.empty}
              </p>
            ) : (
              <>
                <LocalMap places={shown} today={today} />
                <p className="text-xs text-muted">{SPECIAL_TEXT.mapHint}</p>
                <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
                  {shown.map((place) => (
                    <LocalPlaceCard key={place.id} place={place} today={today} />
                  ))}
                </div>
                <LoadMore hasMore={list.hasMore} more={list.more} onMore={list.loadMore} shown={shown.length} total={list.total} />
              </>
            )}
            {section === "market" && <p className="text-xs text-muted">{SPECIAL_TEXT.marketNote}</p>}
            {section === "oreum" && <p className="text-xs text-muted">{SPECIAL_TEXT.oreumNote}</p>}
            {section === "beach" && <p className="text-xs text-muted">{SPECIAL_TEXT.beachNote}</p>}
            {section === "olle" && <p className="text-xs text-muted">{SPECIAL_TEXT.olleNote}</p>}
          </>
        )}
      </section>

      <p className="text-xs text-muted">{SPECIAL_TEXT.notice}</p>
    </div>
  );
}

/** 오일장 칸 맨 위 띠: 오늘 서는 장(곳 수는 실제 계산값). 오늘을 아직 모르면(서버에서 그리는 중) 띠를 그리지 않음 */
function MarketTodayBand({ markets, today }: { markets: LocalPlace[]; today: string | null }) {
  if (today === null) return null;
  const open = markets.filter((p) => isOpenToday(p, today)).map((p) => p.name);
  const color = sectionColor("market");
  return (
    <p
      className="rounded-card px-4 py-3 text-sm font-bold"
      style={open.length > 0 ? { background: color, color: "#fff" } : { border: `2px dashed ${color}`, color }}
    >
      {open.length > 0 ? SPECIAL_TEXT.marketToday(open) : SPECIAL_TEXT.marketNone}
    </p>
  );
}
