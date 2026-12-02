import { describe, expect, it } from "vitest";
import { KIND_GENRE, type Festival, type FestivalGenre, type FestivalKind } from "./festivals";
import { countByGenre, countPinShapes, cultureStatusText, upcomingByGenre } from "./culture";

const make = (
  id: string,
  kind: FestivalKind,
  months: number[],
  dates?: { start: string; end: string },
  genre: FestivalGenre = KIND_GENRE[kind],
): Festival => ({
  id,
  kind,
  genre,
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

describe("upcomingByGenre", () => {
  it("전시·예술: 열린 것 → 한 달 안에 시작하는 것, 끝난 것 · 먼 것은 빼고", () => {
    expect(upcomingByGenre(sample, "art", TODAY).map((f) => f.id)).toEqual(["open-show", "soon-show"]);
  });
  it("공연·음악은 공연만", () => {
    expect(upcomingByGenre(sample, "music", TODAY).map((f) => f.id)).toEqual(["concert"]);
  });
  it("축제·행사: 이번 달 · 다음 달(가까운 순)", () => {
    expect(upcomingByGenre(sample, "festival", TODAY).map((f) => f.id)).toEqual(["penguin", "snow"]);
  });
  it("한 칸에 전시와 축제가 섞이면 날짜가 정해진 전시가 먼저", () => {
    const mixed = [
      make("old-town", "festival", [12], undefined, "heritage"),
      make("history-show", "exhibition", [12], { start: "2026-11-30", end: "2026-12-20" }, "heritage"),
    ];
    expect(upcomingByGenre(mixed, "heritage", TODAY).map((f) => f.id)).toEqual(["history-show", "old-town"]);
  });
  it("그 분야가 없으면 빈 목록", () => {
    expect(upcomingByGenre(sample, "space", TODAY)).toEqual([]);
  });
});

describe("countByGenre · countPinShapes", () => {
  it("아홉 칸 모두 숫자가 있고(없으면 0), 끝난 것은 세지 않는다", () => {
    expect(countByGenre(sample, TODAY)).toEqual({
      art: 3, music: 1, film: 0, festival: 3, hobby: 0, space: 0, nature: 0, heritage: 0, popup: 0,
    });
  });
  it("핀 모양별: 해마다(축제) 3 · 날짜가 정해진 것 4", () => {
    expect(countPinShapes(sample, TODAY)).toEqual({ yearly: 3, dated: 4 });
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
