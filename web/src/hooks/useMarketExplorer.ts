"use client";

// 전통시장 화면의 상태(분류 · 지역 · 검색어 · 오늘 장날)를 한 곳에서 다룹니다.
// 화면 파일은 이 훅이 돌려준 값만 그립니다. 서버가 생기면 여기서 lib/api.ts 를 부르게 바꿉니다.
import { useState, useSyncExternalStore } from "react";
import {
  MARKETS,
  filterMarkets,
  jejuDayOfMonth,
  type MarketFilter,
  type MarketTag,
  type RegionFilter,
} from "@/lib/markets";

// 날짜는 바뀔 때 알려 주는 곳이 없어서 구독할 것이 없습니다(자정을 넘기면 새로고침해야 바뀝니다).
const subscribeNothing = () => () => {};

export function useMarketExplorer() {
  const [filter, setFilter] = useState<MarketFilter>({
    tag: null,
    region: "전체",
    keyword: "",
    openTodayOnly: false,
  });
  // 이 화면은 빌드할 때 미리 만들어 두므로, "오늘"은 브라우저에서만 셉니다.
  // 서버에서 그릴 때는 null(아직 모름) → 장날 표시 없이 그렸다가 브라우저에서 채웁니다.
  const today = useSyncExternalStore(subscribeNothing, () => jejuDayOfMonth(new Date()), () => null);

  const markets =
    today === null
      ? filterMarkets(MARKETS, { ...filter, openTodayOnly: false }, 0)
      : filterMarkets(MARKETS, filter, today);

  return {
    filter,
    today,
    markets,
    setTag: (tag: MarketTag | null) => setFilter((f) => ({ ...f, tag })),
    setRegion: (region: RegionFilter) => setFilter((f) => ({ ...f, region })),
    setKeyword: (keyword: string) => setFilter((f) => ({ ...f, keyword })),
    toggleOpenToday: () => setFilter((f) => ({ ...f, openTodayOnly: !f.openTodayOnly })),
    reset: () => setFilter({ tag: null, region: "전체", keyword: "", openTodayOnly: false }),
  };
}
