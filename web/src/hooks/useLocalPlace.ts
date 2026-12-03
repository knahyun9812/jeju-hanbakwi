"use client";

// 특별한 제주 한 곳(상세 화면). 없는 id 는 "notfound", 서버가 꺼져 있으면 "error" 로 알려 줍니다.
import { useEffect, useState } from "react";
import { getLocalPlace, NotFoundError, type LocalPlace } from "@/lib/api";
import type { DetailStatus } from "./useFestivalDetail";

export function useLocalPlace(id: string) {
  const [place, setPlace] = useState<LocalPlace | null>(null);
  const [status, setStatus] = useState<DetailStatus>("loading");
  const [attempt, setAttempt] = useState(0); // 바뀌면 다시 불러옵니다

  useEffect(() => {
    const controller = new AbortController();
    getLocalPlace(id, controller.signal)
      .then((p) => {
        setPlace(p);
        setStatus("ready");
      })
      .catch((e) => {
        if (!controller.signal.aborted) setStatus(e instanceof NotFoundError ? "notfound" : "error");
      });
    return () => controller.abort();
  }, [id, attempt]);

  return {
    place,
    status,
    retry: () => {
      setStatus("loading");
      setAttempt((n) => n + 1);
    },
  };
}
