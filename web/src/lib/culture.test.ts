import { describe, expect, it } from "vitest";
import { KIND_GENRE, type Festival, type FestivalGenre, type FestivalKind } from "./festivals";
import { countByGenre, countPinShapes } from "./culture";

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
