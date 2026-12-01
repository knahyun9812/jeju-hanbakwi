"use client";

// 지역축제 · 팝업 화면의 상태(분류 · 지역 · 검색어 · 달)를 한 곳에서 다룹니다.
// 화면 파일은 이 훅이 돌려준 값만 그립니다. 자료는 useFestivals 가 서버(GET /festivals)에서 불러옵니다.
import { useState } from "react";
import { useFestivals } from "./useFestivals";
import { useJejuToday } from "./useJejuToday";
import {
  filterFestivals,
  monthOf,
  type FestivalFilter,
  type FestivalRegion,
  type FestivalTag,
} from "@/lib/festivals";

const EMPTY: FestivalFilter = { tag: null, region: "전체", keyword: "", month: null };

export function useFestivalExplorer() {
  const [filter, setFilter] = useState<FestivalFilter>(EMPTY);
  // 서버에서 그릴 때는 null(아직 모름) → 브라우저에서 끝난 팝업을 빼고 다시 줄 세웁니다.
  const today = useJejuToday();
  const { festivals, status, retry } = useFestivals();

  return {
    filter,
    today,
    currentMonth: today === null ? null : monthOf(today),
    status,
    retry,
    /** 서버에서 받은 전체(특산품 줄이 축제 이름을 찾을 때 씀) */
    allFestivals: festivals,
    festivals: filterFestivals(festivals, filter, today),
    setTag: (tag: FestivalTag | null) => setFilter((f) => ({ ...f, tag })),
    setRegion: (region: FestivalRegion) => setFilter((f) => ({ ...f, region })),
    setKeyword: (keyword: string) => setFilter((f) => ({ ...f, keyword })),
    setMonth: (month: number | null) => setFilter((f) => ({ ...f, month })),
    reset: () => setFilter(EMPTY),
  };
}
