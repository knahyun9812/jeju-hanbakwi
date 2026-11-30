"use client";

// 지역축제 화면의 상태(분류 · 지역 · 검색어 · 달)를 한 곳에서 다룹니다.
// 화면 파일은 이 훅이 돌려준 값만 그립니다. 서버가 생기면 여기서 lib/api.ts 를 부르게 바꿉니다.
import { useState, useSyncExternalStore } from "react";
import {
  FESTIVALS,
  filterFestivals,
  jejuMonth,
  type FestivalFilter,
  type FestivalRegion,
  type FestivalTag,
} from "@/lib/festivals";

// 달은 바뀔 때 알려 주는 곳이 없어서 구독할 것이 없습니다(달이 바뀌면 새로고침해야 바뀝니다).
const subscribeNothing = () => () => {};

const EMPTY: FestivalFilter = { tag: null, region: "전체", keyword: "", month: null };

export function useFestivalExplorer() {
  const [filter, setFilter] = useState<FestivalFilter>(EMPTY);
  // 이 화면은 빌드할 때 미리 만들어 두므로, "이번 달"은 브라우저에서만 셉니다.
  // 서버에서 그릴 때는 null(아직 모름) → 1월 기준 순서로 그렸다가 브라우저에서 다시 줄 세웁니다.
  const currentMonth = useSyncExternalStore(subscribeNothing, () => jejuMonth(new Date()), () => null);

  const festivals = filterFestivals(FESTIVALS, filter, currentMonth ?? 1);

  return {
    filter,
    currentMonth,
    festivals,
    setTag: (tag: FestivalTag | null) => setFilter((f) => ({ ...f, tag })),
    setRegion: (region: FestivalRegion) => setFilter((f) => ({ ...f, region })),
    setKeyword: (keyword: string) => setFilter((f) => ({ ...f, keyword })),
    setMonth: (month: number | null) => setFilter((f) => ({ ...f, month })),
    reset: () => setFilter(EMPTY),
  };
}
