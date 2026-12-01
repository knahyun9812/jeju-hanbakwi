import { describe, expect, it } from "vitest";
import { addDays, daysFor, isOnDay, parseWhen, shortDay, weekday, weekendDays, whenLabel } from "./when";

describe("날짜 계산", () => {
  it("요일 · 날짜 더하기 (달 · 해 넘김)", () => {
    expect(weekday("2026-12-01")).toBe(2); // 화요일
    expect(addDays("2026-12-31", 1)).toBe("2027-01-01");
    expect(shortDay("2026-12-05")).toBe("12.5(토)");
  });
  it("이번 주말: 평일 → 다가오는 토 · 일, 토요일 → 토 · 일, 일요일 → 그날만", () => {
    expect(weekendDays("2026-12-01")).toEqual(["2026-12-05", "2026-12-06"]);
    expect(weekendDays("2026-12-05")).toEqual(["2026-12-05", "2026-12-06"]);
    expect(weekendDays("2026-12-06")).toEqual(["2026-12-06"]);
  });
  it("주소의 ?when= 읽기", () => {
    expect(parseWhen("today")).toBe("today");
    expect(parseWhen("2026-12-09")).toBe("2026-12-09");
    expect(parseWhen("tomorrow")).toBeNull();
    expect(parseWhen(null)).toBeNull();
  });
  it("When → 날짜들 · 제목 글 (오늘을 모르면 null)", () => {
    expect(daysFor("weekend", "2026-12-01")).toEqual(["2026-12-05", "2026-12-06"]);
    expect(daysFor("today", null)).toBeNull();
    expect(daysFor(null, "2026-12-01")).toBeNull();
    expect(whenLabel("weekend", "2026-12-01")).toBe("이번 주말 12.5(토) ~ 12.6(일)");
    expect(whenLabel("2026-12-09", "2026-12-01")).toBe("12.9(수)");
  });
});

describe("isOnDay", () => {
  it("팝업 · 전시 · 공연은 기간 안이면 (첫날 · 마지막 날 포함)", () => {
    const show = { dates: { start: "2026-12-05", end: "2026-12-10" } };
    expect(isOnDay(show, "2026-12-05")).toBe(true);
    expect(isOnDay(show, "2026-12-10")).toBe(true);
    expect(isOnDay(show, "2026-12-11")).toBe(false);
  });
  it("축제는 공공데이터 개최 기간의 월-일로 예상 (해를 넘기는 것도)", () => {
    expect(isOnDay({ lastHeld: { start: "2026-04-04", end: "2026-04-05" } }, "2027-04-05")).toBe(true);
    expect(isOnDay({ lastHeld: { start: "2026-04-04", end: "2026-04-05" } }, "2026-12-05")).toBe(false);
    expect(isOnDay({ lastHeld: { start: "2026-12-20", end: "2027-01-10" } }, "2027-01-03")).toBe(true);
    expect(isOnDay({}, "2026-12-05")).toBe(false);
  });
});
