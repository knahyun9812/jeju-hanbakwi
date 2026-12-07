"use client";

// 관리자 AI 입력의 상태: 말 → 미리보기(DB 그대로) → 고른 줄 적용 → 결과.
// 미리보기를 받은 뒤 말을 바꾸거나 새로 시키면 이전 미리보기는 버립니다(엉뚱한 줄을 적용하지 않게).
import { useCallback, useRef, useState } from "react";
import { adminAiApply, adminAiPlan, type AdminAiPlan, type AdminAiResult } from "@/lib/api";
import { adminErrorText } from "@/lib/admin";
import { initialSelection, toApplyBody } from "@/lib/adminAi";

export type AiStatus = "idle" | "planning" | "preview" | "applying" | "done" | "error";

export function useAdminAi(token: string) {
  const [status, setStatus] = useState<AiStatus>("idle");
  const [plan, setPlan] = useState<AdminAiPlan | null>(null);
  const [selected, setSelected] = useState<number[]>([]);
  const [results, setResults] = useState<AdminAiResult[]>([]);
  const [error, setError] = useState("");
  const controller = useRef<AbortController | null>(null);

  const ask = useCallback(
    async (command: string) => {
      if (!command.trim()) return;
      controller.current?.abort();
      const current = new AbortController();
      controller.current = current;
      setStatus("planning");
      setPlan(null);
      setResults([]);
      setError("");
      try {
        const next = await adminAiPlan(command.trim(), token, current.signal);
        setPlan(next);
        setSelected(initialSelection(next.actions));
        setStatus("preview");
      } catch (reason) {
        if (current.signal.aborted) return;
        setError(adminErrorText(reason));
        setStatus("error");
      }
    },
    [token],
  );

  const toggle = useCallback((index: number) => {
    setSelected((now) => (now.includes(index) ? now.filter((i) => i !== index) : [...now, index]));
  }, []);

  const apply = useCallback(async () => {
    if (!plan) return;
    const body = toApplyBody(plan.actions, selected);
    if (!body.length) return;
    setStatus("applying");
    setError("");
    try {
      const response = await adminAiApply(body, token);
      setResults(response.results);
      setStatus("done");
    } catch (reason) {
      // 미리보기는 남겨 두고 오류만 보여 줍니다(다시 적용을 누를 수 있게)
      setError(adminErrorText(reason));
      setStatus("preview");
    }
  }, [plan, selected, token]);

  const reset = useCallback(() => {
    controller.current?.abort();
    setStatus("idle");
    setPlan(null);
    setSelected([]);
    setResults([]);
    setError("");
  }, []);

  return { status, plan, selected, results, error, ask, toggle, apply, reset };
}
