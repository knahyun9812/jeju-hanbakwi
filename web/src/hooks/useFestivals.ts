"use client";

// 서버에서 축제 · 팝업 목록을 불러오고 "불러오는 중 · 오류 · 완료" 상태를 함께 돌려줍니다.
// 서버가 꺼져 있어도 화면이 죽지 않도록 오류를 잡아 status 로 알려 주고, retry 로 다시 불러옵니다.
import { useEffect, useState } from "react";
import { fetchFestivals } from "@/lib/api";
import type { Festival } from "@/lib/festivals";

export type LoadStatus = "loading" | "error" | "ready";

export function useFestivals() {
  const [festivals, setFestivals] = useState<Festival[]>([]);
  const [status, setStatus] = useState<LoadStatus>("loading");
  const [attempt, setAttempt] = useState(0); // 바뀌면 다시 불러옵니다

  useEffect(() => {
    const controller = new AbortController();
    fetchFestivals(controller.signal)
      .then((items) => {
        setFestivals(items);
        setStatus("ready");
      })
      .catch(() => {
        if (!controller.signal.aborted) setStatus("error");
      });
    return () => controller.abort(); // 화면을 떠나면 받던 것을 그만둡니다
  }, [attempt]);

  return {
    festivals,
    status,
    retry: () => {
      setStatus("loading");
      setAttempt((n) => n + 1);
    },
  };
}
