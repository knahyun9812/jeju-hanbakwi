import { describe, expect, it } from "vitest";
import type { Festival } from "./festivals";
import { parseFavorites, pickFavorites, toggleFavorite } from "./favorites";

const f = (id: string) => ({ id }) as Festival;

describe("parseFavorites", () => {
  it("저장된 id 목록을 읽고, 겹친 것은 한 번만", () => {
    expect(parseFavorites('["a","b","a"]')).toEqual(["a", "b"]);
  });
  it("비었거나 깨진 글은 빈 목록", () => {
    expect(parseFavorites(null)).toEqual([]);
    expect(parseFavorites("{망가짐")).toEqual([]);
    expect(parseFavorites('{"a":1}')).toEqual([]);
    expect(parseFavorites('["a",3,null]')).toEqual(["a"]);
  });
});

describe("toggleFavorite", () => {
  it("없으면 맨 앞에 담고, 있으면 뺀다", () => {
    expect(toggleFavorite(["a"], "b")).toEqual(["b", "a"]);
    expect(toggleFavorite(["b", "a"], "b")).toEqual(["a"]);
  });
});

describe("pickFavorites", () => {
  it("담은 순서대로, 서버에 없는 id 는 건너뛴다", () => {
    expect(pickFavorites([f("a"), f("b"), f("c")], ["c", "gone", "a"]).map((x) => x.id)).toEqual(["c", "a"]);
  });
});

describe("pickFavorites 특별한 제주", () => {
  it("문화생활과 특별한 제주를 한 목록에 담아도 각자 제 것만 찾는다", () => {
    const local = [{ id: "market-1", name: "오일장" }];
    expect(pickFavorites(local, ["a", "market-1"]).map((x) => x.name)).toEqual(["오일장"]);
  });
});
