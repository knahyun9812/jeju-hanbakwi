import { describe, expect, it } from "vitest";
import {
  filterFestivals,
  isHeldIn,
  jejuMonth,
  monthsLabel,
  monthsUntil,
  type Festival,
  type FestivalFilter,
} from "./festivals";

const make = (id: string, months: number[], extra: Partial<Festival> = {}): Festival => ({
  id,
  name: `${id} 축제`,
  region: "제주시",
  place: "",
  lat: 33.4,
  lng: 126.5,
  months,
  summary: "",
  highlights: [],
  tags: [],
  ...extra,
});
const sample = [
  make("spring", [4], { tags: ["꽃"] }),
  make("winter", [12, 1], { region: "서귀포시", tags: ["해돋이"] }),
  make("autumn", [10], { highlights: ["방어회"], tags: ["먹거리"] }),
];
const all: FestivalFilter = { tag: null, region: "전체", keyword: "", month: null };

describe("jejuMonth", () => {
  it("UTC 로는 11월 말이어도 한국 시간이 12월이면 12", () => {
    expect(jejuMonth(new Date("2026-11-30T20:00:00Z"))).toBe(12);
  });
});

describe("isHeldIn · monthsUntil", () => {
  it("해를 넘기는 축제는 12월과 1월 모두 열림", () => {
    expect(isHeldIn({ months: [12, 1] }, 1)).toBe(true);
    expect(isHeldIn({ months: [12, 1] }, 2)).toBe(false);
  });
  it("이번 달이면 0, 지난 달이면 다음 해까지 남은 달", () => {
    expect(monthsUntil({ months: [4] }, 4)).toBe(0);
    expect(monthsUntil({ months: [4] }, 5)).toBe(11);
    expect(monthsUntil({ months: [12, 1] }, 11)).toBe(1);
  });
});

describe("monthsLabel", () => {
  it("한 달 · 여러 달", () => {
    expect(monthsLabel({ months: [10] })).toBe("10월");
    expect(monthsLabel({ months: [12, 1] })).toBe("12 ~ 1월");
  });
});

describe("filterFestivals", () => {
  it("이번 달에 가까운 순으로 줄 세운다", () => {
    expect(filterFestivals(sample, all, 11).map((f) => f.id)).toEqual(["winter", "spring", "autumn"]);
  });
  it("달로 고르면 그 달 축제만", () => {
    expect(filterFestivals(sample, { ...all, month: 1 }, 11).map((f) => f.id)).toEqual(["winter"]);
  });
  it("분류 · 지역 · 즐길 거리 검색", () => {
    expect(filterFestivals(sample, { ...all, tag: "꽃" }, 1).map((f) => f.id)).toEqual(["spring"]);
    expect(filterFestivals(sample, { ...all, region: "서귀포시" }, 1).map((f) => f.id)).toEqual(["winter"]);
    expect(filterFestivals(sample, { ...all, keyword: "방어" }, 1).map((f) => f.id)).toEqual(["autumn"]);
  });
  it("맞는 곳이 없으면 빈 목록", () => {
    expect(filterFestivals(sample, { ...all, month: 7 }, 1)).toEqual([]);
  });
});
