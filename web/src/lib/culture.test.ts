import { describe, expect, it } from "vitest";
import type { Festival, FestivalKind } from "./festivals";
import { countByKind, cultureStatusText, upcomingByKind } from "./culture";

const make = (id: string, kind: FestivalKind, months: number[], dates?: { start: string; end: string }): Festival => ({
  id,
  kind,
  icon: "fish",
  name: id,
  region: "제주시",
  place: "",
  lat: 33.4,
  lng: 126.5,
  months,
  ...(dates ? { dates } : {}),
  summary: "",
  highlights: [],
  tags: [],
});

const TODAY = "2026-12-01";
const sample = [
  make("open-show", "exhibition", [11, 12], { start: "2026-11-28", end: "2026-12-03" }),
  make("soon-show", "exhibition", [12], { start: "2026-12-05", end: "2026-12-10" }),
  make("far-show", "exhibition", [2], { start: "2027-02-13", end: "2027-02-18" }),
  make("ended-show", "exhibition", [11], { start: "2026-11-14", end: "2026-11-26" }),
  make("concert", "performance", [12], { start: "2026-12-08", end: "2026-12-08" }),
  make("penguin", "festival", [12]),
  make("snow", "festival", [1]),
  make("canola", "festival", [4]),
];

describe("upcomingByKind", () => {
  it("전시: 열린 것 → 한 달 안에 시작하는 것, 끝난 것 · 먼 것은 빼고", () => {
    expect(upcomingByKind(sample, "exhibition", TODAY).map((f) => f.id)).toEqual(["open-show", "soon-show"]);
  });
  it("공연은 공연만", () => {
    expect(upcomingByKind(sample, "performance", TODAY).map((f) => f.id)).toEqual(["concert"]);
  });
  it("축제: 이번 달 · 다음 달(가까운 순)", () => {
    expect(upcomingByKind(sample, "festival", TODAY).map((f) => f.id)).toEqual(["penguin", "snow"]);
  });
  it("그 분야가 없으면 빈 목록", () => {
    expect(upcomingByKind(sample, "popup", TODAY)).toEqual([]);
  });
});

describe("countByKind", () => {
  it("끝난 것은 세지 않는다", () => {
    expect(countByKind(sample, TODAY)).toEqual({ festival: 3, popup: 0, exhibition: 3, performance: 1, sport: 0 });
  });
});

describe("cultureStatusText", () => {
  it("날짜가 있으면 진행 중 · D-day, 축제는 달 표시", () => {
    expect(cultureStatusText(sample[0], TODAY)).toBe("진행 중 · 12.3까지");
    expect(cultureStatusText(sample[1], TODAY)).toBe("D-4 · 12.5 시작");
    expect(cultureStatusText(sample[5], TODAY)).toBe("이번 달 열려요");
    expect(cultureStatusText(sample[7], TODAY)).toBe("4월");
  });
});
