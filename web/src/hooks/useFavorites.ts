"use client";

// 나만의 리스트(즐겨찾기) 상태. 담은 id 를 이 브라우저의 localStorage 에 저장합니다(로그인 없음).
// 카드 · 상세 · 나만의 리스트 화면이 같은 목록을 보도록, 작은 저장소 하나를 useSyncExternalStore 로 함께 씁니다.
// 개인 모드 등으로 저장소를 못 쓰면(try/catch) 이번 방문 동안만 기억하고, 화면은 그대로 동작합니다.
import { useSyncExternalStore } from "react";
import { FAVORITES_KEY, parseFavorites, toggleFavorite } from "@/lib/favorites";

const listeners = new Set<() => void>();
const EMPTY: string[] = [];
let cache: string[] | null = null;

function read(): string[] {
  if (cache === null) {
    try {
      cache = parseFavorites(window.localStorage.getItem(FAVORITES_KEY));
    } catch {
      cache = [];
    }
  }
  return cache;
}

function write(ids: string[]) {
  cache = ids;
  try {
    window.localStorage.setItem(FAVORITES_KEY, JSON.stringify(ids));
  } catch {
    // 저장소를 못 써도 이번 방문 동안은 cache 로 기억합니다.
  }
  listeners.forEach((listener) => listener());
}

function subscribe(listener: () => void) {
  listeners.add(listener);
  // 다른 탭에서 담거나 빼면 이 탭도 따라 바뀌게 합니다.
  const onStorage = (event: StorageEvent) => {
    if (event.key !== FAVORITES_KEY) return;
    cache = null;
    listener();
  };
  window.addEventListener("storage", onStorage);
  return () => {
    listeners.delete(listener);
    window.removeEventListener("storage", onStorage);
  };
}

export function useFavorites() {
  // 서버에서 그릴 때는 빈 목록 → 브라우저에서 저장된 목록으로 다시 그립니다.
  const ids = useSyncExternalStore(subscribe, read, () => EMPTY);
  return {
    ids,
    has: (id: string) => ids.includes(id),
    toggle: (id: string) => write(toggleFavorite(read(), id)),
  };
}
