"use client";

// 도움말 챗봇 상태: 열림 여부 · 고른 것 목록. 말풍선과 선택지는 lib/helpBot.ts 가 계산합니다.
// 서버를 부르지 않으므로 불러오는 중 · 오류 상태가 없습니다(정해 둔 답만 씀).
import { useCallback, useMemo, useState } from "react";
import { helpChoices, helpThread, type HelpPick } from "@/lib/helpBot";

export function useHelpBot() {
  const [open, setOpen] = useState(false);
  const [picks, setPicks] = useState<HelpPick[]>([]);
  const thread = useMemo(() => helpThread(picks), [picks]);
  const choices = useMemo(() => helpChoices(picks), [picks]);
  const choose = useCallback((pick: HelpPick) => setPicks((prev) => [...prev, pick]), []);
  const toggle = useCallback(() => setOpen((v) => !v), []);
  const close = useCallback(() => setOpen(false), []);
  return { open, toggle, close, thread, choices, choose };
}
