"use client";

// 나만의 리스트 탭: 하트를 누른 문화생활을 최근에 담은 순으로 보여 줍니다(카드는 문화생활 탭과 같은 분야 색 카드).
// 목록 위에는 담은 곳만 핀으로 꽂은 지도를 두어 어디에 있는지 한눈에 봅니다(홈 지도와 같은 CultureMap).
// 담은 id 는 이 브라우저에 있고(useFavorites), 행사 내용은 서버(GET /festivals)에서 받아 맞춰 봅니다.
import Link from "next/link";
import { Heart } from "lucide-react";
import { CultureMap } from "@/components/CultureMap";
import { DeckCard } from "@/components/DeckCard";
import { LoadState } from "@/components/LoadState";
import { useFavorites } from "@/hooks/useFavorites";
import { useFestivals } from "@/hooks/useFestivals";
import { useJejuToday } from "@/hooks/useJejuToday";
import { pickFavorites } from "@/lib/favorites";
import { MY_LIST_TEXT } from "@/lib/brand";

export default function MyListPage() {
  const { ids } = useFavorites();
  const { festivals, status, retry } = useFestivals();
  const today = useJejuToday();
  const items = pickFavorites(festivals, ids);
  const gone = status === "ready" ? ids.length - items.length : 0;

  return (
    <div className="space-y-6">
      <header className="space-y-1 pt-2">
        <h1 className="text-2xl font-black md:text-3xl">{MY_LIST_TEXT.title}</h1>
        <p className="text-sm text-muted">{MY_LIST_TEXT.hint}</p>
      </header>

      {ids.length === 0 ? (
        <div className="space-y-4 rounded-card border border-dashed border-line bg-surface p-8 text-center">
          <Heart size={32} className="mx-auto text-primary" aria-hidden="true" />
          <p className="font-semibold">{MY_LIST_TEXT.empty}</p>
          <Link href="/culture" className="inline-block rounded-pill bg-ink px-5 py-2.5 text-sm font-bold text-white">
            {MY_LIST_TEXT.browse}
          </Link>
        </div>
      ) : status !== "ready" ? (
        <LoadState status={status} onRetry={retry} />
      ) : (
        <section aria-label={MY_LIST_TEXT.title} className="space-y-3">
          <h2 className="text-lg font-bold">
            {MY_LIST_TEXT.count} <span className="text-muted">{items.length}곳</span>
          </h2>
          {items.length > 0 && (
            <CultureMap
              festivals={items}
              today={today}
              heading={MY_LIST_TEXT.mapHeading}
              hint={MY_LIST_TEXT.mapHint}
            />
          )}
          <div className="grid grid-cols-1 gap-6 sm:grid-cols-2 lg:grid-cols-3">
            {items.map((festival) => (
              <DeckCard key={festival.id} festival={festival} today={today} />
            ))}
          </div>
          {gone > 0 && <p className="text-xs text-muted">{MY_LIST_TEXT.gone(gone)}</p>}
        </section>
      )}
    </div>
  );
}
