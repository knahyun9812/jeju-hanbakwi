"use client";

// 나눠 받는 목록 하나의 상태: 첫 묶음 · 「더 보기」 · 다시 시도.
// key(조건을 글자로 바꾼 것)가 바뀌면 받은 목록과 cursor 를 버리고 처음부터 받습니다.
// 계산은 lib/paging.ts, 서버 부르기는 lib/api.ts 의 함수를 fetchPage 로 받아 씁니다.
import { useCallback, useEffect, useRef, useState } from "react";
import {
  canLoadMore,
  emptyList,
  hasMore,
  startMore,
  withFirstError,
  withFirstPage,
  withMoreError,
  withMorePage,
  type Page,
  type PageCursor,
  type PagedList,
} from "@/lib/paging";

type FetchPage<T> = (cursor: PageCursor | null, signal: AbortSignal) => Promise<Page<T>>;

export function usePagedList<T extends { id: string | number }>(key: string, fetchPage: FetchPage<T>) {
  const [attempt, setAttempt] = useState(0); // 「다시 불러오기」마다 1 씩 올려 처음부터 다시 받습니다
  const fullKey = `${key}#${attempt}`;
  const [stored, setStored] = useState<PagedList<T>>(() => emptyList<T>(fullKey));
  // 조건이 바뀐 첫 그림에서는 앞 조건의 목록을 보이지 않고 바로 「불러오는 중」
  const list = stored.key === fullKey ? stored : emptyList<T>(fullKey);

  // 화면이 그릴 때마다 새로 만든 함수가 와도 다시 받지 않게, 가장 최근 것만 기억해 둡니다.
  const fetchRef = useRef(fetchPage);
  useEffect(() => {
    fetchRef.current = fetchPage;
  });

  // 「더 보기」를 보낸 뒤 화면이 다시 그려지기 전에 또 눌러도 한 번만 보내게(상태보다 먼저 바뀜)
  const busyRef = useRef<string | null>(null);
  const moreController = useRef<AbortController | null>(null);

  useEffect(() => {
    const controller = new AbortController();
    busyRef.current = null;
    fetchRef.current(null, controller.signal) // 처음에는 cursor 없이
      .then((page) => setStored(withFirstPage(emptyList<T>(fullKey), fullKey, page)))
      .catch(() => {
        if (!controller.signal.aborted) setStored(withFirstError(emptyList<T>(fullKey), fullKey));
      });
    return () => {
      controller.abort(); // 조건이 바뀌면 받던 첫 묶음 · 더 보기를 그만둡니다
      moreController.current?.abort();
    };
  }, [fullKey]);

  const loadMore = useCallback(() => {
    if (!canLoadMore(list) || busyRef.current === fullKey) return;
    const sent = list.nextCursor as PageCursor; // 받은 값을 그대로 보냄
    busyRef.current = fullKey;
    const controller = new AbortController();
    moreController.current = controller;
    setStored((prev) => startMore(prev));
    fetchRef.current(sent, controller.signal)
      .then((page) => setStored((prev) => withMorePage(prev, fullKey, sent, page)))
      .catch(() => {
        if (!controller.signal.aborted) setStored((prev) => withMoreError(prev, fullKey));
      })
      .finally(() => {
        if (busyRef.current === fullKey) busyRef.current = null;
      });
  }, [list, fullKey]);

  const retry = useCallback(() => setAttempt((n) => n + 1), []);

  return {
    items: list.items,
    total: list.total,
    status: list.status,
    more: list.more,
    hasMore: hasMore(list),
    loadMore,
    /** 첫 묶음을 처음부터 다시 받습니다(더 보기 실패는 loadMore 로 다시) */
    retry,
  };
}
