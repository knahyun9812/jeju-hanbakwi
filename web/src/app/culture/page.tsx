"use client";

// 문화생활 탭: 분야 줄(아홉 분야, 분야 색) → 그 분야 카드를 한 장씩 옆으로 넘겨 보기 → 자료 출처.
// 분야는 주소의 ?genre= 로 받습니다(홈 3 × 3 아래 버튼 · 지도 핀 · 상세의 "← 분야 카드"가 이 주소로 옴). 없으면 전시·예술.
// 카드는 상태 칩(진행 중 · 곧 시작 · 지난, 처음엔 진행 중)으로 나눠 20장씩 받습니다(GET /festivals?genre=&status=).
// 행사가 50개 넘는 달에도 지금 볼 수 있는 것부터 보이게 하려는 것. 아래 「더 보기」로 이어 받습니다.
// 분야 칸의 개수는 전체(GET /festivals/all)로 셉니다.
import { Suspense, useState } from "react";
import { useSearchParams } from "next/navigation";
import { CardDeck } from "@/components/CardDeck";
import { GenreTabs } from "@/components/GenreTabs";
import { LoadMore } from "@/components/LoadMore";
import { LoadState } from "@/components/LoadState";
import { StatusChips } from "@/components/StatusChips";
import { useFestivalExplorer } from "@/hooks/useFestivalExplorer";
import { usePagedList } from "@/hooks/usePagedList";
import { fetchFestivalPage, festivalQueryKey, type FestivalStatus, type StatusCounts } from "@/lib/api";
import { genreLabel, parseGenre, type FestivalGenre } from "@/lib/festivals";
import { CULTURE_TEXT, FESTIVAL_TEXT } from "@/lib/brand";

// useSearchParams 는 주소를 읽을 때까지 기다려야 해서 Suspense 안에서 씁니다(Next.js 규칙).
export default function CulturePage() {
  return (
    <Suspense>
      <CultureFromUrl />
    </Suspense>
  );
}

function CultureFromUrl() {
  const genre = parseGenre(useSearchParams().get("genre")) ?? "art";
  // 분야가 바뀌면(key) 카드 묶음을 처음(1번 카드)부터 다시 그립니다.
  return <CultureView key={genre} genre={genre} />;
}

function CultureView({ genre }: { genre: FestivalGenre }) {
  const explorer = useFestivalExplorer({ genre });
  const [chosen, setChosen] = useState<FestivalStatus>("now");
  // 칩 개수는 칩과 상관없이 같은 값이라(서버가 status 만 빼고 셈) 첫 묶음에서 받아 두고 칩을 바꿔도 그대로 씁니다.
  const [counts, setCounts] = useState<StatusCounts | null>(null);
  // 문화공간은 늘 열려 있어 칩 없이 전부 보여 줍니다.
  const status = genre === "space" ? null : chosen;
  // 분야 · 칩이 바뀌면 key 가 달라져 받은 카드 · cursor 를 버리고 처음부터 받습니다.
  const query = { genre, status };
  const cards = usePagedList(festivalQueryKey(query), (cursor, signal) =>
    fetchFestivalPage(query, cursor, signal).then((page) => {
      setCounts(page.counts);
      return page;
    }),
  );
  const { items: festivals, status: loadStatus } = cards;
  const label = genreLabel(genre);
  return (
    <div className="space-y-6">
      <header className="space-y-1 pt-2">
        <h1 className="text-2xl font-black md:text-3xl">{CULTURE_TEXT.title}</h1>
        <p className="text-sm text-muted">{CULTURE_TEXT.hint}</p>
      </header>

      <GenreTabs selected={genre} counts={explorer.genreCounts} />

      <section aria-label={`${label} 카드`} className="space-y-3">
        <h2 className="text-lg font-bold">
          {status ? CULTURE_TEXT.statusTitle(status, label) : CULTURE_TEXT.deckTitle(label)}{" "}
          {loadStatus === "ready" && <span className="text-muted">{cards.total}곳</span>}
        </h2>
        {status && <StatusChips selected={status} color={`var(--genre-${genre})`} counts={counts} onSelect={setChosen} />}
        {loadStatus !== "ready" ? (
          <LoadState status={loadStatus} onRetry={cards.retry} />
        ) : festivals.length === 0 ? (
          <p className="rounded-card border border-dashed border-line bg-surface p-8 text-center font-semibold">
            {status ? CULTURE_TEXT.statusNone(status, label) : FESTIVAL_TEXT.genreNone(label)}
          </p>
        ) : (
          <>
            <CardDeck key={status ?? "all"} festivals={festivals} today={explorer.today} />
            <LoadMore hasMore={cards.hasMore} more={cards.more} onMore={cards.loadMore} shown={festivals.length} total={cards.total} />
          </>
        )}
      </section>

      <p className="text-xs text-muted">{FESTIVAL_TEXT.notice}</p>
    </div>
  );
}
