"use client";

// 나만의 리스트 탭: 하트를 누른 문화생활을 최근에 담은 순으로 보여 줍니다(카드는 문화생활 탭과 같은 분야 색 카드).
// 목록 위에는 담은 곳만 핀으로 꽂은 지도를 두어 어디에 있는지 한눈에 봅니다(홈 지도와 같은 CultureMap).
// 담은 id 는 이 브라우저에 있고(useFavorites), 행사 내용은 서버(GET /festivals)에서 받아 맞춰 봅니다.
// 특별한 제주(GET /local)에서 담은 곳도 같은 지도에 칸 색 핀으로, 목록은 문화생활 카드 아래에 따로 둡니다.
// 특별한 제주를 못 불러와도(예전 서버) 문화생활 리스트는 그대로 보이게, 그쪽 오류는 조용히 넘깁니다.
// 위의 두 칸으로 "가고 싶은 곳(하트)"과 "다녀온 곳(날짜와 함께 기록, useVisited)"을 나눠 봅니다.
// 다녀온 곳 카드에는 「후기 쓰기」 버튼을 두어 그곳 상세의 후기 칸(#reviews)으로 바로 보냅니다.
// 제목 옆 「목록 / 캘린더」로 내 캘린더(MyCalendar)를 엽니다: 행사 기간 · 갈 날(usePlans) · 다녀온 날을 한 달에 모아 봅니다.
import { useState } from "react";
import Link from "next/link";
import { Heart, MessageCircle } from "lucide-react";
import { CultureMap } from "@/components/CultureMap";
import { DeckCard } from "@/components/DeckCard";
import { LocalPlaceCard } from "@/components/LocalPlaceCard";
import { LoadState } from "@/components/LoadState";
import { MyCalendar } from "@/components/MyCalendar";
import { VisitBar } from "@/components/VisitBar";
import { useFavorites } from "@/hooks/useFavorites";
import { useFestivals } from "@/hooks/useFestivals";
import { useJejuToday } from "@/hooks/useJejuToday";
import { useLocalPlaces } from "@/hooks/useLocalPlaces";
import { usePlans } from "@/hooks/usePlans";
import { useVisited } from "@/hooks/useVisited";
import { pickFavorites } from "@/lib/favorites";
import { detailHref } from "@/lib/festivalMap";
import { localDetailHref, localPins } from "@/lib/localPlaces";
import { wishIds } from "@/lib/visited";
import type { Festival } from "@/lib/festivals";
import type { LocalPlace } from "@/lib/api";
import type { CalendarPlace } from "@/lib/calendar";
import type { Plans } from "@/lib/plans";
import { MY_LIST_TEXT, REVIEW_TEXT, SPECIAL_TEXT } from "@/lib/brand";

type Tab = "wish" | "visited";
type View = "list" | "calendar";

export default function MyListPage() {
  const favorites = useFavorites();
  const { visits, mark, unmark } = useVisited();
  const { festivals, status, retry } = useFestivals();
  const today = useJejuToday();
  const local = useLocalPlaces();
  const plans = usePlans();
  const [tab, setTab] = useState<Tab>("wish");
  const [view, setView] = useState<View>("list");
  const wish = wishIds(favorites.ids, visits);
  const visitedOn = new Map(visits.map((v) => [v.id, v.date]));
  const tabs: { key: Tab; label: string; count: number }[] = [
    { key: "wish", label: MY_LIST_TEXT.wishTab, count: wish.length },
    { key: "visited", label: MY_LIST_TEXT.visitedTab, count: visits.length },
  ];

  // 되돌리면 가고 싶은 곳으로 돌아가도록, 그사이 하트를 뺐더라도 다시 담습니다.
  const undo = (id: string) => {
    unmark(id);
    if (!favorites.has(id)) favorites.toggle(id);
  };

  const empty = favorites.ids.length === 0 && visits.length === 0;
  const views: { key: View; label: string }[] = [
    { key: "list", label: MY_LIST_TEXT.viewList },
    { key: "calendar", label: MY_LIST_TEXT.viewCalendar },
  ];

  return (
    <div className="space-y-6">
      <header className="space-y-1 pt-2">
        <div className="flex items-center justify-between gap-3">
          <h1 className="text-2xl font-black md:text-3xl">{MY_LIST_TEXT.title}</h1>
          {!empty && status === "ready" && (
            <div role="group" aria-label={MY_LIST_TEXT.viewLabel} className="flex shrink-0 rounded-pill border border-line bg-surface p-1">
              {views.map((v) => (
                <button
                  key={v.key}
                  type="button"
                  aria-pressed={view === v.key}
                  onClick={() => setView(v.key)}
                  className={`rounded-pill px-3 py-1 text-sm font-bold ${view === v.key ? "bg-ink text-white" : "text-muted"}`}
                >
                  {v.label}
                </button>
              ))}
            </div>
          )}
        </div>
        <p className="text-sm text-muted">{MY_LIST_TEXT.hint}</p>
      </header>

      {empty ? (
        <div className="space-y-4 rounded-card border border-dashed border-line bg-surface p-8 text-center">
          <Heart size={32} className="mx-auto text-primary" aria-hidden="true" />
          <p className="font-semibold">{MY_LIST_TEXT.empty}</p>
          <Link href="/culture" className="inline-block rounded-pill bg-ink px-5 py-2.5 text-sm font-bold text-white">
            {MY_LIST_TEXT.browse}
          </Link>
        </div>
      ) : status !== "ready" ? (
        <LoadState status={status} onRetry={retry} />
      ) : view === "calendar" ? (
        <CalendarView
          festivals={festivals}
          places={local.places}
          ids={[...new Set([...favorites.ids, ...visits.map((v) => v.id)])]}
          wish={wish}
          plans={plans.plans}
          visits={visits}
          today={today}
        />
      ) : (
        <>
          <div role="tablist" aria-label={MY_LIST_TEXT.title} className="flex gap-2">
            {tabs.map((t) => (
              <button
                key={t.key}
                type="button"
                role="tab"
                aria-selected={tab === t.key}
                onClick={() => setTab(t.key)}
                className={`rounded-pill border-2 px-4 py-2 text-sm font-bold ${
                  tab === t.key ? "border-ink bg-ink text-white" : "border-line bg-surface"
                }`}
              >
                {t.label} {t.count}
              </button>
            ))}
          </div>
          {tab === "visited" && visits.length === 0 ? (
            <p className="rounded-card border border-dashed border-line bg-surface p-6 text-center text-sm">
              {MY_LIST_TEXT.visitedEmpty}
            </p>
          ) : (
            <PlaceList
              key={tab}
              ids={tab === "wish" ? wish : visits.map((v) => v.id)}
              heading={tab === "wish" ? MY_LIST_TEXT.wishTab : MY_LIST_TEXT.visitedTab}
              mapHeading={tab === "wish" ? MY_LIST_TEXT.mapHeading : MY_LIST_TEXT.visitedMapHeading}
              mapHint={tab === "wish" ? MY_LIST_TEXT.mapHint : MY_LIST_TEXT.visitedMapHint}
              festivals={festivals}
              places={local.places}
              localReady={local.status === "ready"}
              today={today}
              visitedOn={visitedOn}
              onVisit={mark}
              onUndo={undo}
              plans={plans.plans}
              onPlan={plans.set}
              onClearPlan={plans.clear}
            />
          )}
        </>
      )}
    </div>
  );
}

type ListProps = {
  ids: string[];
  heading: string;
  mapHeading: string;
  mapHint: string;
  festivals: Festival[];
  places: LocalPlace[];
  localReady: boolean;
  today: string | null;
  visitedOn: Map<string, string>;
  onVisit: (id: string, date: string) => void;
  onUndo: (id: string) => void;
  plans: Plans;
  onPlan: (id: string, date: string) => void;
  onClearPlan: (id: string) => void;
};

/** 한 칸(가고 싶은 곳 / 다녀온 곳)의 지도 + 카드 목록. 카드마다 아래에 다녀왔어요 · 되돌리기 줄을 붙입니다. */
function PlaceList({ ids, heading, mapHeading, mapHint, festivals, places, localReady, today, visitedOn, onVisit, onUndo, plans, onPlan, onClearPlan }: ListProps) {
  const items = pickFavorites(festivals, ids);
  const localItems = pickFavorites(places, ids);
  const total = items.length + localItems.length;
  // 특별한 제주를 다 불러온 뒤에만 셉니다(못 불러왔으면 그쪽 담은 곳을 "끝나서 빠짐"으로 잘못 셈)
  const gone = localReady ? ids.length - total : 0;
  const bar = (id: string, name: string, href: string) => (
    <>
      <VisitBar
        name={name}
        today={today}
        visitedOn={visitedOn.get(id)}
        onVisit={(date) => onVisit(id, date)}
        onUndo={() => onUndo(id)}
        planOn={plans[id]}
        onPlan={(date) => onPlan(id, date)}
        onClearPlan={() => onClearPlan(id)}
      />
      {visitedOn.has(id) && (
        <Link
          href={`${href}#reviews`}
          aria-label={`${name} ${REVIEW_TEXT.writeButton}`}
          className="inline-flex items-center justify-center gap-1.5 rounded-pill border border-line bg-surface px-3 py-1.5 text-sm font-bold hover:border-primary"
        >
          <MessageCircle size={14} aria-hidden="true" />
          {REVIEW_TEXT.writeButton}
        </Link>
      )}
    </>
  );

  return (
    <section aria-label={heading} className="space-y-3">
      <h2 className="text-lg font-bold">
        {heading} <span className="text-muted">{total}곳</span>
      </h2>
      {total > 0 && (
        <CultureMap
          festivals={items}
          today={today}
          heading={mapHeading}
          hint={mapHint}
          extraPins={localPins(localItems, today)}
        />
      )}
      <div className="grid grid-cols-1 gap-6 sm:grid-cols-2 lg:grid-cols-3">
        {items.map((festival) => (
          <div key={festival.id} className="flex flex-col gap-2">
            <DeckCard festival={festival} today={today} />
            {bar(festival.id, festival.name, detailHref(festival.id))}
          </div>
        ))}
      </div>
      {localItems.length > 0 && (
        <>
          <h3 className="pt-2 text-base font-bold">
            {SPECIAL_TEXT.localHeading} <span className="text-muted">{localItems.length}곳</span>
          </h3>
          <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {localItems.map((place) => (
              <div key={place.id} className="flex flex-col gap-2">
                <LocalPlaceCard place={place} today={today} />
                {bar(place.id, place.name, localDetailHref(place.id))}
              </div>
            ))}
          </div>
        </>
      )}
      {gone > 0 && <p className="text-xs text-muted">{MY_LIST_TEXT.gone(gone)}</p>}
    </section>
  );
}

type CalendarViewProps = {
  festivals: Festival[];
  places: LocalPlace[];
  /** 담았거나 다녀온 곳 id 모두(이름 · 기간을 찾을 곳) */
  ids: string[];
  wish: string[];
  plans: Plans;
  visits: { id: string; date: string }[];
  today: string | null;
};

/** 내 캘린더에 넘길 곳(이름 · 기간)과 상세 주소를 행사 · 특별한 제주에서 모읍니다. */
function CalendarView({ festivals, places, ids, wish, plans, visits, today }: CalendarViewProps) {
  const items = pickFavorites(festivals, ids);
  const localItems = pickFavorites(places, ids);
  const calendarPlaces: CalendarPlace[] = [
    ...items.map((f) => ({ id: f.id, name: f.name, dates: f.dates })),
    ...localItems.map((p) => ({ id: p.id, name: p.name })),
  ];
  const links = new Map([
    ...items.map((f) => [f.id, detailHref(f.id)] as const),
    ...localItems.map((p) => [p.id, localDetailHref(p.id)] as const),
  ]);
  return <MyCalendar input={{ places: calendarPlaces, wish, plans, visits }} links={links} today={today} />;
}
