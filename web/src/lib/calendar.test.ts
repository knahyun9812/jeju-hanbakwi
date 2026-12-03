import { describe, expect, it } from "vitest";
import { dayItems, monthGrid, monthOf, periodBands, shiftMonth, type CalendarInput } from "./calendar";

describe("달 계산", () => {
  it("달 옮기기 (해 넘김)", () => {
    expect(monthOf("2026-12-05")).toBe("2026-12");
    expect(shiftMonth("2026-12", 1)).toBe("2027-01");
    expect(shiftMonth("2027-01", -1)).toBe("2026-12");
    expect(shiftMonth("2026-03", -14)).toBe("2025-01");
  });
  it("달의 칸: 일요일 시작, 7칸씩, 그 달이 아니면 null", () => {
    const weeks = monthGrid("2026-12"); // 12월 1일은 화요일, 31일까지
    expect(weeks.every((w) => w.length === 7)).toBe(true);
    expect(weeks[0]).toEqual([null, null, "2026-12-01", "2026-12-02", "2026-12-03", "2026-12-04", "2026-12-05"]);
    expect(weeks.flat().filter(Boolean)).toHaveLength(31);
    expect(weeks[weeks.length - 1].slice(0, 5)).toEqual(["2026-12-27", "2026-12-28", "2026-12-29", "2026-12-30", "2026-12-31"]);
    expect(monthGrid("2027-02").flat().filter(Boolean)).toHaveLength(28);
    expect(monthGrid("2028-02").flat().filter(Boolean)).toHaveLength(29); // 윤년
  });
});

const input: CalendarInput = {
  places: [
    { id: "show", name: "겨울 전시", dates: { start: "2026-11-28", end: "2026-12-10" } },
    { id: "pop", name: "팝업", dates: { start: "2026-12-05", end: "2026-12-06" } },
    { id: "late", name: "늦은 공연", dates: { start: "2026-12-11", end: "2027-01-03" } },
    { id: "oreum", name: "새별오름" },
    { id: "done", name: "다녀온 전시", dates: { start: "2026-12-01", end: "2026-12-31" } },
  ],
  wish: ["show", "pop", "late", "oreum"],
  plans: { pop: "2026-12-05", oreum: "2026-12-05", done: "2026-12-05" },
  visits: [
    { id: "done", date: "2026-12-05" },
    { id: "gone", date: "2026-12-05" }, // 끝나서 이름을 모르는 곳
  ],
};

describe("dayItems", () => {
  it("다녀온 날 → 갈 날 → 기간 순으로 모은다", () => {
    expect(dayItems("2026-12-05", input)).toEqual([
      { id: "done", name: "다녀온 전시", type: "visit" },
      { id: "pop", name: "팝업", type: "plan" },
      { id: "oreum", name: "새별오름", type: "plan" },
      { id: "show", name: "겨울 전시", type: "period" },
      { id: "pop", name: "팝업", type: "period" },
    ]);
  });
  it("다녀온 곳의 기간 · 갈 날은 찍지 않는다, 없는 날은 빈 목록", () => {
    expect(dayItems("2026-12-20", input)).toEqual([{ id: "late", name: "늦은 공연", type: "period" }]);
    expect(dayItems("2026-12-25", { ...input, wish: [] })).toEqual([]);
  });
});

describe("periodBands", () => {
  it("그 기간에 걸친 것만, 겹치지 않으면 같은 줄을 다시 쓴다", () => {
    expect(periodBands("2026-12-01", "2026-12-31", input)).toEqual([
      { id: "show", name: "겨울 전시", start: "2026-11-28", end: "2026-12-10", lane: 0 },
      { id: "pop", name: "팝업", start: "2026-12-05", end: "2026-12-06", lane: 1 },
      { id: "late", name: "늦은 공연", start: "2026-12-11", end: "2027-01-03", lane: 0 },
    ]);
    expect(periodBands("2027-02-01", "2027-02-28", input)).toEqual([]);
  });
  it("주마다 나누면 앞에서 끝난 띠의 줄을 비워 위로 올린다", () => {
    // 12.13 ~ 19 주: 겨울 전시 · 팝업은 끝났으니 늦은 공연이 맨 위 줄
    expect(periodBands("2026-12-13", "2026-12-19", input)).toEqual([
      { id: "late", name: "늦은 공연", start: "2026-12-11", end: "2027-01-03", lane: 0 },
    ]);
  });
});
