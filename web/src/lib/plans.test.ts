import { describe, expect, it } from "vitest";
import { clearPlan, parsePlans, setPlan } from "./plans";

describe("parsePlans", () => {
  it("저장된 갈 날을 읽는다", () => {
    expect(parsePlans('{"a":"2026-12-20","b":"2027-01-02"}')).toEqual({ a: "2026-12-20", b: "2027-01-02" });
  });
  it("비었거나 깨진 글 · 날짜가 이상한 칸은 버린다", () => {
    expect(parsePlans(null)).toEqual({});
    expect(parsePlans("{망가짐")).toEqual({});
    expect(parsePlans("[1,2]")).toEqual({});
    expect(parsePlans('{"a":"내일","b":3,"c":"2026-12-01"}')).toEqual({ c: "2026-12-01" });
  });
});

describe("setPlan · clearPlan", () => {
  it("정하고 바꾸고 지운다(원래 표는 그대로)", () => {
    const one = setPlan({}, "a", "2026-12-20");
    const two = setPlan(one, "a", "2026-12-24");
    expect(one).toEqual({ a: "2026-12-20" });
    expect(two).toEqual({ a: "2026-12-24" });
    expect(clearPlan(two, "a")).toEqual({});
    expect(clearPlan(two, "없음")).toEqual(two);
  });
});
