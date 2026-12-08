import { describe, expect, it } from "vitest";
import { deckCounter, deckIndex, pairCounter, pairs } from "./deck";

describe("deckIndex", () => {
  it("스크롤 위치를 카드 번호로(가장 가까운 카드)", () => {
    expect(deckIndex(0, 1000, 300, 5)).toBe(0);
    expect(deckIndex(140, 1000, 300, 5)).toBe(0);
    expect(deckIndex(160, 1000, 300, 5)).toBe(1);
    expect(deckIndex(610, 1000, 300, 5)).toBe(2);
  });
  it("끝까지 밀면 마지막 카드", () => {
    expect(deckIndex(999, 1000, 300, 5)).toBe(4);
  });
  it("카드가 없거나 너비를 모르면 0", () => {
    expect(deckIndex(100, 0, 300, 0)).toBe(0);
    expect(deckIndex(100, 1000, 0, 5)).toBe(0);
  });
});

describe("deckCounter", () => {
  it("1부터 셉니다", () => {
    expect(deckCounter(0, 32)).toBe("1 / 32");
    expect(deckCounter(0, 0)).toBe("0 / 0");
  });
});

describe("pairs · pairCounter (한 장에 위아래 두 카드)", () => {
  it("두 개씩 묶고, 홀수면 마지막 장은 하나", () => {
    expect(pairs([1, 2, 3, 4, 5])).toEqual([[1, 2], [3, 4], [5]]);
    expect(pairs([])).toEqual([]);
  });
  it("몇 번째 카드들인지", () => {
    expect(pairCounter(0, 12)).toBe("1–2 / 12");
    expect(pairCounter(5, 11)).toBe("11 / 11");
    expect(pairCounter(0, 0)).toBe("0 / 0");
  });
});
