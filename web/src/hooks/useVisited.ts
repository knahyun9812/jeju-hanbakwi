"use client";

// 다녀온 곳 상태. 기록({id, date})을 이 브라우저의 localStorage 에 저장합니다(로그인 없음).
// useFavorites 와 같은 방식: 작은 저장소 하나를 useSyncExternalStore 로 여러 화면이 함께 씁니다.
// 저장소를 못 쓰면(개인 모드 등) 이번 방문 동안만 기억하고, 화면은 그대로 동작합니다.
import { useSyncExternalStore } from "react";
import { markVisited, parseVisited, unmarkVisited, VISITED_KEY, type Visit } from "@/lib/visited";

const listeners = new Set<() => void>();
const EMPTY: Visit[] = [];
let cache: Visit[] | null = null;

function read(): Visit[] {
  if (cache === null) {
    try {
      cache = parseVisited(window.localStorage.getItem(VISITED_KEY));
    } catch {
      cache = [];
    }
  }
  return cache;
}

function write(visits: Visit[]) {
  cache = visits;
  try {
    window.localStorage.setItem(VISITED_KEY, JSON.stringify(visits));
  } catch {
    // 저장소를 못 써도 이번 방문 동안은 cache 로 기억합니다.
  }
  listeners.forEach((listener) => listener());
}

function subscribe(listener: () => void) {
  listeners.add(listener);
  // 다른 탭에서 기록하면 이 탭도 따라 바뀌게 합니다.
  const onStorage = (event: StorageEvent) => {
    if (event.key !== VISITED_KEY) return;
    cache = null;
    listener();
  };
  window.addEventListener("storage", onStorage);
  return () => {
    listeners.delete(listener);
    window.removeEventListener("storage", onStorage);
  };
}

export function useVisited() {
  const visits = useSyncExternalStore(subscribe, read, () => EMPTY);
  return {
    visits,
    mark: (id: string, date: string) => write(markVisited(read(), id, date)),
    unmark: (id: string) => write(unmarkVisited(read(), id)),
  };
}
