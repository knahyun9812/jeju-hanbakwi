"use client";

// 문화생활 상세: 상세(공식 정보 · 꿀팁)를 먼저 불러오고, AI 꿀팁은 따로 뒤이어 불러옵니다.
// AI 는 몇 초 걸려서, 상세가 AI 를 기다리지 않게 나눴습니다. 서버가 꺼져 있어도 화면은 오류 안내로 그려집니다.
import { useEffect, useState } from "react";
import { fetchAiTips, fetchFestivalDetail, NotFoundError, type AiTips, type FestivalDetail } from "@/lib/api";

export type DetailStatus = "loading" | "error" | "notfound" | "ready";
export type AiStatus = "loading" | "error" | "ready";

export function useFestivalDetail(id: string) {
  const [detail, setDetail] = useState<FestivalDetail | null>(null);
  const [status, setStatus] = useState<DetailStatus>("loading");
  const [ai, setAi] = useState<AiTips | null>(null);
  const [aiStatus, setAiStatus] = useState<AiStatus>("loading");
  const [attempt, setAttempt] = useState(0); // 바뀌면 다시 불러옵니다

  useEffect(() => {
    const controller = new AbortController();
    fetchFestivalDetail(id, controller.signal)
      .then((d) => {
        setDetail(d);
        setStatus("ready");
      })
      .catch((e) => {
        if (!controller.signal.aborted) setStatus(e instanceof NotFoundError ? "notfound" : "error");
      });
    fetchAiTips(id, controller.signal)
      .then((tips) => {
        setAi(tips);
        setAiStatus("ready");
      })
      .catch(() => {
        if (!controller.signal.aborted) setAiStatus("error");
      });
    return () => controller.abort(); // 화면을 떠나면 받던 것을 그만둡니다
  }, [id, attempt]);

  return {
    detail,
    status,
    ai,
    aiStatus,
    retry: () => {
      setStatus("loading");
      setAiStatus("loading");
      setAttempt((n) => n + 1);
    },
  };
}
