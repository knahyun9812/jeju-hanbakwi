"use client";

// 갈 날 상태. {id: 날짜} 표를 이 브라우저의 localStorage 에 저장합니다(로그인 없음).
// useVisited 와 같은 방식: 작은 저장소 하나를 useSyncExternalStore 로 여러 화면이 함께 씁니다.
// 저장소를 못 쓰면(개인 모드 등) 이번 방문 동안만 기억하고, 화면은 그대로 동작합니다.
import { useSyncExternalStore } from "react";
import { clearPlan, parsePlans, PLANS_KEY, setPlan, type Plans } from "@/lib/plans";

const listeners = new Set<() => void>();
const EMPTY: Plans = {};
let cache: Plans | null = null;

function read(): Plans {
  if (cache === null) {
    try {
      cache = parsePlans(window.localStorage.getItem(PLANS_KEY));
    } catch {
      cache = {};
    }
  }
  return cache;
}

function write(plans: Plans) {
  cache = plans;
  try {
    window.localStorage.setItem(PLANS_KEY, JSON.stringify(plans));
  } catch {
    // 저장소를 못 써도 이번 방문 동안은 cache 로 기억합니다.
  }
  listeners.forEach((listener) => listener());
}

function subscribe(listener: () => void) {
  listeners.add(listener);
  // 다른 탭에서 바꾸면 이 탭도 따라 바뀌게 합니다.
  const onStorage = (event: StorageEvent) => {
    if (event.key !== PLANS_KEY) return;
    cache = null;
    listener();
  };
  window.addEventListener("storage", onStorage);
  return () => {
    listeners.delete(listener);
    window.removeEventListener("storage", onStorage);
  };
}

export function usePlans() {
  const plans = useSyncExternalStore(subscribe, read, () => EMPTY);
  return {
    plans,
    set: (id: string, date: string) => write(setPlan(read(), id, date)),
    clear: (id: string) => write(clearPlan(read(), id)),
  };
}
