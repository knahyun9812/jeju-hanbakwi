import { describe, expect, it } from "vitest";
import {
  appendUnique,
  canLoadMore,
  emptyList,
  hasMore,
  pageQuery,
  startMore,
  withFirstError,
  withFirstPage,
  withMoreError,
  withMorePage,
  type Page,
  type PagedList,
} from "./paging";

type Row = { id: number };
const rows = (from: number, to: number): Row[] => Array.from({ length: to - from }, (_, i) => ({ id: from + i }));
const page = (from: number, to: number, next: number | null, total = 45): Page<Row> => ({ items: rows(from, to), next_cursor: next, total });

/** 서버 흉내: 0..total 을 size 개씩. 처음엔 cursor 가 null */
function serve(cursor: number | null, size: number, total: number): Page<Row> {
  const start = cursor ?? 0;
  const end = Math.min(start + size, total);
  return page(start, end, end < total ? end : null, total);
}

describe("pageQuery", () => {
  it("처음 요청에는 cursor 를 보내지 않는다", () => {
    expect(pageQuery({ genre: "art" }, null, 20)).toBe("?genre=art&size=20");
    expect(pageQuery({}, null)).toBe("");
  });

  it("다음 요청에는 받은 cursor 와 같은 조건을 그대로 붙인다", () => {
    expect(pageQuery({ section: "oreum", filter: "보통" }, 20, 20)).toBe(`?section=oreum&filter=${encodeURIComponent("보통")}&cursor=20&size=20`);
  });

  it("빈 값(null · 빈 글자 · false)은 빼고 앞뒤 빈칸을 지운다", () => {
    expect(pageQuery({ q: "  감귤 ", region: null, indoor: false, tag: "", month: 0 })).toBe(`?q=${encodeURIComponent("감귤")}&month=0`);
  });
});

describe("목록 상태", () => {
  it("끝까지 넘기면 개수가 맞고, 마지막엔 단추를 숨긴다", () => {
    let list: PagedList<Row> = withFirstPage(emptyList<Row>("k"), "k", serve(null, 20, 45));
    let requests = 0;
    while (canLoadMore(list)) {
      const sent = list.nextCursor!;
      list = startMore(list);
      list = withMorePage(list, "k", sent, serve(sent, 20, 45));
      requests += 1;
    }
    expect(requests).toBe(2);
    expect(list.items.map((r) => r.id)).toEqual(rows(0, 45).map((r) => r.id));
    expect(list.nextCursor).toBeNull();
    expect(hasMore(list)).toBe(false);
  });

  it("결과 0건이면 단추가 없다", () => {
    const list = withFirstPage(emptyList<Row>("k"), "k", { items: [], next_cursor: null, total: 0 });
    expect(list.status).toBe("ready");
    expect(list.items).toEqual([]);
    expect(hasMore(list)).toBe(false);
  });

  it("받는 중에는 다시 받지 않는다(두 번 눌러도 한 번)", () => {
    const loading = startMore(withFirstPage(emptyList<Row>("k"), "k", page(0, 20, 20)));
    expect(canLoadMore(loading)).toBe(false);
    expect(startMore(loading)).toBe(loading);
  });

  it("같은 묶음이 두 번 와도 한 번만 붙는다", () => {
    const first = withFirstPage(emptyList<Row>("k"), "k", page(0, 20, 20));
    const once = withMorePage(startMore(first), "k", 20, page(20, 40, 40));
    // 같은 cursor(20)의 응답이 늦게 또 옴 → 지금 cursor 는 40 이라 버림
    expect(withMorePage({ ...once, more: "loading" }, "k", 20, page(20, 40, 40))).toEqual({ ...once, more: "loading" });
    expect(once.items).toHaveLength(40);
    expect(appendUnique(rows(0, 3), rows(2, 5)).map((r) => r.id)).toEqual([0, 1, 2, 3, 4]);
  });

  it("조건이 바뀐 뒤 늦게 온 앞 조건의 응답은 버린다", () => {
    const old = startMore(withFirstPage(emptyList<Row>("genre=art"), "genre=art", page(0, 20, 20)));
    const fresh = emptyList<Row>("genre=music"); // 조건을 바꾸면 목록 · cursor 를 버리고 처음부터
    expect(withMorePage(fresh, "genre=art", 20, page(20, 40, 40))).toBe(fresh);
    expect(withFirstPage(fresh, "genre=art", page(0, 20, 20))).toBe(fresh);
    expect(withMoreError(fresh, "genre=art")).toBe(fresh);
    expect(old.items).toHaveLength(20);
  });

  it("오류: 첫 묶음 실패는 status, 더 보기 실패는 more 로 남고 받은 것은 그대로", () => {
    expect(withFirstError(emptyList<Row>("k"), "k").status).toBe("error");
    const ready = withFirstPage(emptyList<Row>("k"), "k", page(0, 20, 20));
    const failed = withMoreError(startMore(ready), "k");
    expect(failed.more).toBe("error");
    expect(failed.items).toHaveLength(20);
    expect(canLoadMore(failed)).toBe(true); // 다시 시도할 수 있음
  });
});
