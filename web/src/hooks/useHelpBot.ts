"use client";

// 도움말 챗봇 상태: 열림 여부 · 고른 것 목록. 말풍선과 선택지는 lib/helpBot.ts 가 계산합니다.
// 목차 고르기는 서버를 부르지 않습니다. AI 질문 결과(useHelpAi)도 같은 줄에 쌓아 순서대로 보여 줍니다.
import { useCallback, useMemo, useState } from "react";
import { helpChoices, helpThread, type HelpAiTurn, type HelpEntry, type HelpPick } from "@/lib/helpBot";

export function useHelpBot() {
  const [open, setOpen] = useState(false);
  const [picks, setPicks] = useState<HelpEntry[]>([]);
  const thread = useMemo(() => helpThread(picks), [picks]);
  const choices = useMemo(() => helpChoices(picks), [picks]);
  const choose = useCallback((pick: HelpPick) => setPicks((prev) => [...prev, pick]), []);
  const addTurn = useCallback((turn: HelpAiTurn) => setPicks((prev) => [...prev, turn]), []);
  const toggle = useCallback(() => setOpen((v) => !v), []);
  const close = useCallback(() => setOpen(false), []);
  return { open, toggle, close, thread, choices, choose, addTurn };
}
