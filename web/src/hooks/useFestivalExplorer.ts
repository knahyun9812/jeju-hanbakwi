"use client";

// 첫 화면(문화생활)의 상태(분류 · 지역 · 검색어 · 달)를 한 곳에서 다룹니다.
// 화면 파일은 이 훅이 돌려준 값만 그립니다. 자료는 useFestivals 가 서버(GET /festivals)에서 불러옵니다.
// 처음 분야 · 언제 · 실내만은 주소의 ?genre= · ?when= · ?indoor=1 로 받습니다(지도 핀의 "분야별 전체 보기", 예전 /festivals 주소).
import { useState } from "react";
import { countByGenre } from "@/lib/culture";
import { daysFor, whenLabel, type When } from "@/lib/when";
import { useFestivals } from "./useFestivals";
import { useJejuToday } from "./useJejuToday";
import {
  FESTIVAL_CATEGORIES,
  filterFestivals,
  monthOf,
  type FestivalFilter,
  type FestivalGenre,
  type FestivalRegion,
} from "@/lib/festivals";

const EMPTY: FestivalFilter = { genre: null, tag: null, region: "전체", keyword: "", month: null, when: null, indoorOnly: false };

/** 지금 거르는 조건에 맞는 분류 칸 이름(없으면 "전체") */
function categoryLabel(filter: FestivalFilter): string {
  return FESTIVAL_CATEGORIES.find((c) => c.genre === filter.genre && c.tag === filter.tag)?.label ?? "전체";
}

type Initial = { genre?: FestivalGenre | null; when?: When; indoorOnly?: boolean };

export function useFestivalExplorer(initial: Initial = {}) {
  const [filter, setFilter] = useState<FestivalFilter>({
    ...EMPTY,
    genre: initial.genre ?? null,
    when: initial.when ?? null,
    indoorOnly: initial.indoorOnly ?? false,
  });
  // 서버에서 그릴 때는 null(아직 모름) → 브라우저에서 끝난 것을 빼고 다시 줄 세웁니다.
  const today = useJejuToday();
  const { festivals, status, retry } = useFestivals();

  return {
    filter,
    category: categoryLabel(filter),
    today,
    currentMonth: today === null ? null : monthOf(today),
    /** 고른 "언제"의 날짜들(언제든이면 null) · 목록 제목에 붙일 말 */
    days: daysFor(filter.when ?? null, today),
    whenText: whenLabel(filter.when ?? null, today),
    status,
    retry,
    /** 서버에서 받은 전체(특산품 줄이 축제 이름을 찾을 때 씀) */
    allFestivals: festivals,
    festivals: filterFestivals(festivals, filter, today),
    /** 목차의 칸마다 개수(끝난 것 빼고). 날짜를 아직 모르면 null */
    genreCounts: today === null ? null : countByGenre(festivals, today),
    setCategory: (label: string) => {
      const category = FESTIVAL_CATEGORIES.find((c) => c.label === label) ?? FESTIVAL_CATEGORIES[0];
      setFilter((f) => ({ ...f, genre: category.genre, tag: category.tag }));
    },
    setRegion: (region: FestivalRegion) => setFilter((f) => ({ ...f, region })),
    setKeyword: (keyword: string) => setFilter((f) => ({ ...f, keyword })),
    // 달과 날짜는 함께 고를 수 없어서, 하나를 고르면 다른 하나를 비웁니다.
    setMonth: (month: number | null) => setFilter((f) => ({ ...f, month, when: month === null ? f.when : null })),
    setWhen: (when: When) => setFilter((f) => ({ ...f, when, month: when === null ? f.month : null })),
    setIndoorOnly: (indoorOnly: boolean) => setFilter((f) => ({ ...f, indoorOnly })),
    reset: () => setFilter(EMPTY),
  };
}
