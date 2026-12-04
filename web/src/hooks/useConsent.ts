"use client";

// 개인정보 수집 · 이용 동의 상태. 동의 기록을 이 브라우저의 localStorage 에 둡니다(lib/consent.ts).
// 저장소를 못 쓰면(개인 모드 등) 이번 방문 동안만 기억합니다 — 그래도 로그인 전에 꼭 한 번은 묻습니다.
import { useCallback, useSyncExternalStore } from "react";
import { CONSENT_KEY, consentRecord, hasConsent } from "@/lib/consent";

const listeners = new Set<() => void>();
let memory: boolean | null = null;

function read(): boolean {
  if (memory === null) {
    try {
      memory = hasConsent(window.localStorage.getItem(CONSENT_KEY));
    } catch {
      memory = false;
    }
  }
  return memory;
}

function subscribe(listener: () => void) {
  listeners.add(listener);
  return () => listeners.delete(listener);
}

export function useConsent() {
  // 서버에서 그릴 때는 "동의 안 함"으로 둡니다(브라우저 저장소가 없으니까요).
  const agreed = useSyncExternalStore(subscribe, read, () => false);

  const agree = useCallback(() => {
    memory = true;
    try {
      window.localStorage.setItem(CONSENT_KEY, consentRecord(new Date()));
    } catch {
      // 저장소를 못 써도 이번 방문 동안은 memory 로 기억합니다.
    }
    listeners.forEach((listener) => listener());
  }, []);

  return { agreed, agree };
}
