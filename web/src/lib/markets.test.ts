import { describe, expect, it } from "vitest";
import {
  filterMarkets,
  isOpenOnDay,
  jejuDayOfMonth,
  marketDaysLabel,
  type Market,
  type MarketFilter,
} from "./markets";

const base: Omit<Market, "id" | "name" | "region" | "marketDays" | "foods" | "tags"> = {
  area: "",
  hours: "",
  summary: "",
};
const sample: Market[] = [
  { ...base, id: "a", name: "가 상설", region: "제주시", marketDays: null, foods: ["귤"], tags: ["상설시장"] },
  { ...base, id: "b", name: "나 오일장", region: "서귀포시", marketDays: [2, 7], foods: ["빙떡"], tags: ["오일장", "바닷가"] },
  { ...base, id: "c", name: "다 오일장", region: "제주시", marketDays: [5, 10], foods: ["소라"], tags: ["오일장"] },
];
const all: MarketFilter = { tag: null, region: "전체", keyword: "", openTodayOnly: false };

describe("isOpenOnDay", () => {
  it("상설시장은 늘 열린다", () => {
    expect(isOpenOnDay({ marketDays: null }, 13)).toBe(true);
    expect(isOpenOnDay({ marketDays: null }, 31)).toBe(true);
  });
  it("2·7일장은 끝자리가 2·7인 날에 열린다", () => {
    expect(isOpenOnDay({ marketDays: [2, 7] }, 12)).toBe(true);
    expect(isOpenOnDay({ marketDays: [2, 7] }, 27)).toBe(true);
    expect(isOpenOnDay({ marketDays: [2, 7] }, 13)).toBe(false);
  });
  it("5·10일장은 끝자리 0인 날에도 열린다", () => {
    expect(isOpenOnDay({ marketDays: [5, 10] }, 20)).toBe(true);
    expect(isOpenOnDay({ marketDays: [5, 10] }, 30)).toBe(true);
  });
  it("31일은 오일장으로 세지 않는다", () => {
    expect(isOpenOnDay({ marketDays: [1, 6] }, 31)).toBe(false);
  });
});

describe("jejuDayOfMonth", () => {
  it("UTC 로는 전날이어도 한국 시간 날짜를 돌려준다", () => {
    // UTC 11월 30일 20시 = 한국 12월 1일 새벽 5시
    expect(jejuDayOfMonth(new Date("2026-11-30T20:00:00Z"))).toBe(1);
  });
});

describe("marketDaysLabel", () => {
  it("장날 글", () => {
    expect(marketDaysLabel({ marketDays: [2, 7] })).toBe("2·7일장");
    expect(marketDaysLabel({ marketDays: null })).toBe("매일 열림");
  });
});

describe("filterMarkets", () => {
  it("조건이 없으면 모두", () => {
    expect(filterMarkets(sample, all, 1)).toHaveLength(3);
  });
  it("분류와 지역을 함께 건다", () => {
    const result = filterMarkets(sample, { ...all, tag: "오일장", region: "제주시" }, 1);
    expect(result.map((m) => m.id)).toEqual(["c"]);
  });
  it("먹거리 이름으로도 찾는다", () => {
    expect(filterMarkets(sample, { ...all, keyword: " 빙떡 " }, 1).map((m) => m.id)).toEqual(["b"]);
  });
  it("오늘 장날만 고르면 상설시장과 그날 오일장만 남는다", () => {
    expect(filterMarkets(sample, { ...all, openTodayOnly: true }, 17).map((m) => m.id)).toEqual(["a", "b"]);
  });
  it("맞는 곳이 없으면 빈 목록", () => {
    expect(filterMarkets(sample, { ...all, keyword: "없는말" }, 1)).toEqual([]);
  });
});
