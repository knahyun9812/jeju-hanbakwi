"use client";

// 관리자 목록 하나(사용자 · 문화생활 · 특별한 제주 · 후기)의 상태: 처음 불러오기 · 검색 · 더 보기 · 고치기 · 새로 등록.
// 서버 부르기는 lib/api.ts, 목록 합치기 · 오류 문구는 lib/admin.ts 에 있습니다.
import { useCallback, useEffect, useState } from "react";
import { adminCreate, adminList, adminPatch, type AdminQuery, type AdminResource } from "@/lib/api";
import { adminErrorText, appendPage, replaceItem } from "@/lib/admin";

const PAGE_SIZE = 20;

type Item = { id: string | number };
export type ListStatus = "loading" | "ready" | "error";

export function useAdminList<T extends Item>(resource: AdminResource, token: string, query: Pick<AdminQuery, "q" | "hidden">) {
  const [items, setItems] = useState<T[]>([]);
  const [total, setTotal] = useState(0);
  const [nextCursor, setNextCursor] = useState<number | null>(null);
  // 마지막으로 받은 결과가 "어떤 조건"의 것인지 함께 둡니다. 조건이 바뀌면 key 가 달라져 저절로 「불러오는 중」이 됩니다.
  const [loaded, setLoaded] = useState<{ key: string; error: string }>({ key: "", error: "" });
  const [moreBusy, setMoreBusy] = useState(false);
  const [moreError, setMoreError] = useState({ key: "", text: "" });
  const [busyId, setBusyId] = useState<string | number | null>(null);
  const [actionError, setActionError] = useState({ key: "", text: "" });
  const [attempt, setAttempt] = useState(0); // 「다시 시도」를 누를 때마다 1 씩 올려 다시 불러옵니다

  const { q, hidden } = query;
  const key = JSON.stringify([resource, token, q ?? "", hidden ?? "", attempt]);
  const status: ListStatus = loaded.key !== key ? "loading" : loaded.error ? "error" : "ready";

  useEffect(() => {
    const controller = new AbortController();
    adminList<T>(resource, { q, hidden, size: PAGE_SIZE }, token, controller.signal)
      .then((page) => {
        setItems(page.items);
        setTotal(page.total);
        setNextCursor(page.next_cursor);
        setLoaded({ key, error: "" });
      })
      .catch((reason: unknown) => {
        if (controller.signal.aborted) return; // 검색어가 바뀌어 앞 요청을 취소한 것
        setLoaded({ key, error: adminErrorText(reason) });
      });
    return () => controller.abort();
  }, [resource, token, q, hidden, key]);

  const reload = useCallback(() => setAttempt((n) => n + 1), []);

  const loadMore = useCallback(async () => {
    if (nextCursor === null || moreBusy) return;
    setMoreBusy(true);
    setMoreError({ key, text: "" });
    try {
      const page = await adminList<T>(resource, { q, hidden, size: PAGE_SIZE, cursor: nextCursor }, token);
      setItems((prev) => appendPage(prev, page.items));
      setTotal(page.total);
      setNextCursor(page.next_cursor);
    } catch (reason) {
      setMoreError({ key, text: adminErrorText(reason) });
    } finally {
      setMoreBusy(false);
    }
  }, [resource, token, q, hidden, nextCursor, moreBusy, key]);

  /** 보낸 칸만 고칩니다(숨김 · 정지도 이것). 성공하면 목록의 그 줄을 바로 바꿉니다. 실패하면 문구를 돌려줍니다. */
  const update = useCallback(
    async (id: string | number, changes: Record<string, unknown>): Promise<string | null> => {
      setBusyId(id);
      setActionError({ key, text: "" });
      try {
        const updated = await adminPatch<T>(resource, id, changes, token);
        setItems((prev) => replaceItem(prev, updated));
        return null;
      } catch (reason) {
        const message = adminErrorText(reason);
        setActionError({ key, text: message });
        return message;
      } finally {
        setBusyId(null);
      }
    },
    [resource, token, key],
  );

  /** 새로 등록. 성공하면 목록 맨 위에 넣습니다. 실패하면 문구를 돌려줍니다. */
  const create = useCallback(
    async (body: Record<string, unknown>): Promise<string | null> => {
      if (resource !== "festivals" && resource !== "local") return null;
      try {
        const made = await adminCreate<T>(resource, body, token);
        setItems((prev) => [made, ...prev]);
        setTotal((n) => n + 1);
        return null;
      } catch (reason) {
        return adminErrorText(reason);
      }
    },
    [resource, token],
  );

  return {
    items,
    total,
    hasMore: nextCursor !== null,
    status,
    error: loaded.error,
    moreBusy,
    // 조건이 바뀌면 앞 조건의 오류 문구는 보이지 않게
    moreError: moreError.key === key ? moreError.text : "",
    busyId,
    actionError: actionError.key === key ? actionError.text : "",
    reload,
    loadMore,
    update,
    create,
  };
}
