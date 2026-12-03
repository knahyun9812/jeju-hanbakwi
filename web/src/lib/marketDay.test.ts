import { describe, expect, it } from "vitest";
import { isMarketDay, marketDayLabel, marketDaysText, nextMarketDay } from "./marketDay";

describe("오일장 장날", () => {
  it("끝자리로 장날 판단 (10 · 20 · 30일은 10, 31일은 1)", () => {
    expect(isMarketDay("2026-12-07", [2, 7])).toBe(true);
    expect(isMarketDay("2026-12-22", [2, 7])).toBe(true);
    expect(isMarketDay("2026-12-30", [5, 10])).toBe(true);
    expect(isMarketDay("2026-12-31", [1, 6])).toBe(true);
    expect(isMarketDay("2026-12-31", [5, 10])).toBe(false);
  });
  it("다음 장날: 오늘이 장날이면 오늘, 달 · 해를 넘겨도 셈", () => {
    expect(nextMarketDay("2026-12-03", [3, 8])).toBe("2026-12-03");
    expect(nextMarketDay("2026-12-03", [2, 7])).toBe("2026-12-07");
    // 31일 다음은 1일: 5 · 10 장은 1월 5일까지 기다림
    expect(nextMarketDay("2026-12-31", [5, 10])).toBe("2027-01-05");
    expect(nextMarketDay("2026-11-30", [1, 6])).toBe("2026-12-01");
    expect(nextMarketDay("2026-12-03", [])).toBeNull();
  });
  it("표시 글", () => {
    expect(marketDaysText([2, 7])).toBe("2 · 7일");
    expect(marketDayLabel("2026-12-03", "2026-12-03")).toBe("오늘 열려요");
    expect(marketDayLabel("2026-12-09", "2026-12-03")).toBe("다음 장 12월 9일");
    expect(marketDayLabel(null, "2026-12-03")).toBe("");
  });
});
