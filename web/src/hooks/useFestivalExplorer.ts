"use client";

// 문화생활 목록 화면의 상태(분류 · 지역 · 검색어 · 달)를 한 곳에서 다룹니다.
// 화면 파일은 이 훅이 돌려준 값만 그립니다. 자료는 useFestivals 가 서버(GET /festivals)에서 불러옵니다.
// 처음 분야는 주소의 ?kind= 로 받습니다(홈의 "전시 23곳 전체 보기" → /festivals?kind=exhibition).
import { useState } from "react";
import { useFestivals } from "./useFestivals";
import { useJejuToday } from "./useJejuToday";
import {
  FESTIVAL_CATEGORIES,
  filterFestivals,
  monthOf,
  type FestivalFilter,
  type FestivalKind,
  type FestivalRegion,
} from "@/lib/festivals";

const EMPTY: FestivalFilter = { kind: null, tag: null, region: "전체", keyword: "", month: null };

/** 지금 거르는 조건에 맞는 분류 칸 이름(없으면 "전체") */
function categoryLabel(filter: FestivalFilter): string {
  return FESTIVAL_CATEGORIES.find((c) => c.kind === filter.kind && c.tag === filter.tag)?.label ?? "전체";
}

export function useFestivalExplorer(initialKind: FestivalKind | null = null) {
  const [filter, setFilter] = useState<FestivalFilter>({ ...EMPTY, kind: initialKind });
  // 서버에서 그릴 때는 null(아직 모름) → 브라우저에서 끝난 것을 빼고 다시 줄 세웁니다.
  const today = useJejuToday();
  const { festivals, status, retry } = useFestivals();

  return {
    filter,
    category: categoryLabel(filter),
    today,
    currentMonth: today === null ? null : monthOf(today),
    status,
    retry,
    /** 서버에서 받은 전체(특산품 줄이 축제 이름을 찾을 때 씀) */
    allFestivals: festivals,
    festivals: filterFestivals(festivals, filter, today),
    setCategory: (label: string) => {
      const category = FESTIVAL_CATEGORIES.find((c) => c.label === label) ?? FESTIVAL_CATEGORIES[0];
      setFilter((f) => ({ ...f, kind: category.kind, tag: category.tag }));
    },
    setRegion: (region: FestivalRegion) => setFilter((f) => ({ ...f, region })),
    setKeyword: (keyword: string) => setFilter((f) => ({ ...f, keyword })),
    setMonth: (month: number | null) => setFilter((f) => ({ ...f, month })),
    reset: () => setFilter(EMPTY),
  };
}
