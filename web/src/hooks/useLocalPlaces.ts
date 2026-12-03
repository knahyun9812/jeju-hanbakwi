"use client";

// 특별한 제주 203곳을 한 번에 불러옵니다(칸을 바꿀 때마다 다시 부르지 않고 화면에서 나눔 — 칩 숫자도 바로 셈).
// 서버가 꺼져 있어도 화면이 죽지 않도록 오류를 status 로 알려 주고, retry 로 다시 불러옵니다.
import { useEffect, useState } from "react";
import { getLocalPlaces, type LocalPlace } from "@/lib/api";
import type { LoadStatus } from "./useFestivals";

export function useLocalPlaces() {
  const [places, setPlaces] = useState<LocalPlace[]>([]);
  const [status, setStatus] = useState<LoadStatus>("loading");
  const [attempt, setAttempt] = useState(0); // 바뀌면 다시 불러옵니다

  useEffect(() => {
    const controller = new AbortController();
    getLocalPlaces(undefined, controller.signal)
      .then((items) => {
        setPlaces(items);
        setStatus("ready");
      })
      .catch(() => {
        if (!controller.signal.aborted) setStatus("error");
      });
    return () => controller.abort();
  }, [attempt]);

  return {
    places,
    status,
    retry: () => {
      setStatus("loading");
      setAttempt((n) => n + 1);
    },
  };
}
