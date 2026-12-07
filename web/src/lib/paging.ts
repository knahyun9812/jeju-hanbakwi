// 목록을 나눠 받기(docs/api.md 「목록을 나눠 받기」)의 계산. 화면 없이 테스트합니다(paging.test.ts).
// 훅(hooks/usePagedList.ts · useReviews.ts)은 이 함수들로만 상태를 바꿉니다.
//
// 지키는 것
// - 처음 요청에는 cursor 를 보내지 않고, 다음부터는 서버가 준 next_cursor 를 뜻을 풀지 않고 그대로 보냅니다.
// - 조건(검색어 · 필터)이 바뀌면 key 가 달라지고, 앞 조건으로 늦게 온 응답은 버립니다.
// - 「더 보기」를 받는 동안에는 또 받지 않고, 같은 묶음이 두 번 와도 한 번만 붙입니다.

/** 서버가 준 다음 묶음 표시. 화면은 뜻을 풀지 않습니다. */
export type PageCursor = number;

/** 서버의 한 묶음 */
export type Page<T> = { items: T[]; next_cursor: PageCursor | null; total: number };

export type PagedList<T> = {
  /** 어떤 조건의 목록인지(조건이 바뀌면 새 목록) */
  key: string;
  items: T[];
  total: number;
  nextCursor: PageCursor | null;
  /** 첫 묶음: 불러오는 중 · 받음 · 실패 */
  status: "loading" | "ready" | "error";
  /** 「더 보기」: 쉼 · 받는 중 · 실패 */
  more: "idle" | "loading" | "error";
};

type Id = { id: string | number };

/** 새 조건의 빈 목록(첫 묶음을 받는 중) */
export function emptyList<T>(key: string): PagedList<T> {
  return { key, items: [], total: 0, nextCursor: null, status: "loading", more: "idle" };
}

/** 첫 묶음을 받음. 그사이 조건이 바뀌었으면(key 다름) 버립니다. */
export function withFirstPage<T>(list: PagedList<T>, key: string, page: Page<T>): PagedList<T> {
  if (list.key !== key) return list;
  return { key, items: page.items, total: page.total, nextCursor: page.next_cursor, status: "ready", more: "idle" };
}

export function withFirstError<T>(list: PagedList<T>, key: string): PagedList<T> {
  return list.key === key ? { ...list, status: "error" } : list;
}

/** 「더 보기」 단추를 보일지: 첫 묶음을 받았고 다음 묶음이 있을 때(next_cursor 가 null 이면 숨김) */
export function hasMore(list: PagedList<unknown>): boolean {
  return list.status === "ready" && list.nextCursor !== null;
}

/** 지금 다음 묶음을 받으러 가도 되는지(받는 중이면 안 됨 → 두 번 눌러도 한 번만) */
export function canLoadMore(list: PagedList<unknown>): boolean {
  return hasMore(list) && list.more !== "loading";
}

export function startMore<T>(list: PagedList<T>): PagedList<T> {
  return canLoadMore(list) ? { ...list, more: "loading" } : list;
}

/** 다음 묶음을 뒤에 붙입니다. 조건이 바뀌었거나, 보낸 cursor 가 지금 것과 다르면(늦게 온 응답) 버립니다. */
export function withMorePage<T extends Id>(list: PagedList<T>, key: string, sent: PageCursor, page: Page<T>): PagedList<T> {
  if (list.key !== key || list.nextCursor !== sent || list.more !== "loading") return list;
  return { ...list, items: appendUnique(list.items, page.items), total: page.total, nextCursor: page.next_cursor, more: "idle" };
}

export function withMoreError<T>(list: PagedList<T>, key: string): PagedList<T> {
  return list.key === key && list.more === "loading" ? { ...list, more: "error" } : list;
}

/** 뒤에 붙이되, 이미 있는 id 는 한 번만 둡니다. */
export function appendUnique<T extends Id>(items: T[], more: T[]): T[] {
  const seen = new Set(items.map((item) => item.id));
  return [...items, ...more.filter((item) => !seen.has(item.id))];
}

type QueryValue = string | number | boolean | null | undefined;

/**
 * 조건 + cursor + size → "?genre=art&size=20" 같은 주소 뒤쪽.
 * 빈 값(null · undefined · "" · false)은 빼고, cursor 가 null(처음)이면 보내지 않습니다.
 * 같은 조건이면 늘 같은 글자가 나오므로 목록의 key 로도 씁니다.
 */
export function pageQuery(params: Record<string, QueryValue>, cursor: PageCursor | null = null, size?: number): string {
  const query = new URLSearchParams();
  for (const [name, value] of Object.entries(params)) {
    const text = typeof value === "string" ? value.trim() : value;
    if (text === null || text === undefined || text === "" || text === false) continue;
    query.set(name, String(text));
  }
  if (cursor !== null) query.set("cursor", String(cursor));
  if (size !== undefined) query.set("size", String(size));
  const text = query.toString();
  return text ? `?${text}` : "";
}
