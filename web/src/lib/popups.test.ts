import { describe, expect, it } from "vitest";
import type { Festival } from "./festivals";
import { daysBetween, popupStatusText, upcomingPopups } from "./popups";

const make = (id: string, start: string | null, end = ""): Festival => ({
  id,
  kind: start ? "popup" : "festival",
  genre: start ? "popup" : "festival",
  icon: start ? "store" : "fish",
  name: id,
  region: "제주시",
  place: "",
  lat: 33.4,
  lng: 126.5,
  months: [12],
  ...(start ? { dates: { start, end } } : {}),
  summary: "",
  highlights: [],
  tags: [],
});

const TODAY = "2026-11-30";

describe("daysBetween", () => {
  it("달 · 해를 넘겨도 날 수를 센다", () => {
    expect(daysBetween("2026-11-30", "2026-12-01")).toBe(1);
    expect(daysBetween("2026-12-31", "2027-01-01")).toBe(1);
    expect(daysBetween("2026-11-30", "2026-11-30")).toBe(0);
  });
});

describe("upcomingPopups", () => {
  const list = [
    make("festival", null), // 축제는 안내에 넣지 않음
    make("ended", "2026-10-01", "2026-10-31"),
    make("open-long", "2026-11-01", "2027-01-31"),
    make("open-short", "2026-11-20", "2026-12-03"),
    make("soon-late", "2026-12-20", "2026-12-31"),
    make("soon-early", "2026-12-01", "2026-12-31"),
    make("far", "2027-03-01", "2027-03-31"), // 31일보다 멀리
  ];

  it("열린 것(곧 끝나는 것부터) → 곧 열릴 것(먼저 시작하는 것부터)", () => {
    expect(upcomingPopups(list, TODAY).map((f) => f.id)).toEqual([
      "open-short",
      "open-long",
      "soon-early",
      "soon-late",
    ]);
  });
  it("며칠 안까지 볼지 정할 수 있다", () => {
    expect(upcomingPopups(list, TODAY, 5).map((f) => f.id)).toEqual(["open-short", "open-long", "soon-early"]);
  });
  it("없으면 빈 목록", () => {
    expect(upcomingPopups([make("festival", null)], TODAY)).toEqual([]);
  });
});

describe("popupStatusText", () => {
  it("진행 중 · 마지막 날 · 오늘 시작 · D-n", () => {
    expect(popupStatusText(make("a", "2026-11-20", "2027-01-04"), TODAY)).toBe("진행 중 · 1.4까지");
    expect(popupStatusText(make("b", "2026-11-01", "2026-11-30"), TODAY)).toBe("오늘 마지막 날");
    expect(popupStatusText(make("c", "2026-11-30", "2026-12-31"), TODAY)).toBe("진행 중 · 12.31까지");
    expect(popupStatusText(make("d", "2026-12-01", "2026-12-31"), TODAY)).toBe("D-1 · 12.1 시작");
  });
});
