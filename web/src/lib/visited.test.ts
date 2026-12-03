import { describe, expect, it } from "vitest";
import { markVisited, parseVisited, unmarkVisited, wishIds } from "./visited";

describe("parseVisited", () => {
  it("저장된 기록을 읽고, 같은 id 는 앞의 것만", () => {
    const raw = JSON.stringify([
      { id: "a", date: "2026-12-03" },
      { id: "a", date: "2026-11-01" },
      { id: "b", date: "2026-11-20" },
    ]);
    expect(parseVisited(raw)).toEqual([
      { id: "a", date: "2026-12-03" },
      { id: "b", date: "2026-11-20" },
    ]);
  });
  it("비었거나 깨진 글 · 날짜가 이상한 줄은 버린다", () => {
    expect(parseVisited(null)).toEqual([]);
    expect(parseVisited("{망가짐")).toEqual([]);
    expect(parseVisited('{"a":1}')).toEqual([]);
    expect(parseVisited('[null, 3, {"id":"a"}, {"id":"b","date":"어제"}, {"id":"c","date":"2026-12-01"}]')).toEqual([
      { id: "c", date: "2026-12-01" },
    ]);
  });
});

describe("markVisited · unmarkVisited", () => {
  it("맨 앞에 기록하고, 이미 있으면 날짜만 새로", () => {
    const one = markVisited([], "a", "2026-12-01");
    const two = markVisited(one, "b", "2026-12-02");
    expect(two.map((v) => v.id)).toEqual(["b", "a"]);
    expect(markVisited(two, "a", "2026-12-03")).toEqual([
      { id: "a", date: "2026-12-03" },
      { id: "b", date: "2026-12-02" },
    ]);
  });
  it("되돌리면 기록에서 빠진다", () => {
    expect(unmarkVisited([{ id: "a", date: "2026-12-01" }], "a")).toEqual([]);
  });
});

describe("wishIds", () => {
  it("하트 목록에서 다녀온 곳은 뺀다(순서 유지)", () => {
    expect(wishIds(["c", "b", "a"], [{ id: "b", date: "2026-12-01" }])).toEqual(["c", "a"]);
  });
});
