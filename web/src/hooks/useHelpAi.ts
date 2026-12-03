"use client";

// 도움말 AI 자유 질문 상태: 로그인 · 남은 무료 횟수 · 본인 키 · 질문 입력 · 보내는 중.
// 서버는 lib/api.ts, 계산은 lib/helpAi.ts. 결과는 onTurn 으로 대화 줄(useHelpBot)에 넘깁니다.
// 서버가 꺼져 있거나 401 이어도 안내 말풍선만 남기고 화면은 그대로 둡니다.
import { useCallback, useEffect, useRef, useState } from "react";
import { askHelp, fetchHelpUsage, UnauthorizedError } from "@/lib/api";
import { canSend, cleanKey, GEMINI_KEY_STORAGE, helpAiMode, needsKey, shouldSendOwnKey } from "@/lib/helpAi";
import type { HelpAiTurn } from "@/lib/helpBot";
import { useLogin } from "./useLogin";

/** 본인 키는 이 브라우저 저장소에만 둡니다. 개인 모드 등으로 못 쓰면 이번 방문 동안만 기억합니다. */
function readKey(): string | null {
  try {
    return typeof window === "undefined" ? null : window.localStorage.getItem(GEMINI_KEY_STORAGE);
  } catch {
    return null;
  }
}

function writeKey(key: string | null) {
  try {
    if (key) window.localStorage.setItem(GEMINI_KEY_STORAGE, key);
    else window.localStorage.removeItem(GEMINI_KEY_STORAGE);
  } catch {
    // 저장소를 못 써도 state 로는 기억합니다.
  }
}

export function useHelpAi(open: boolean, onTurn: (turn: HelpAiTurn) => void) {
  const login = useLogin();
  const [question, setQuestion] = useState("");
  const [freeLeft, setFreeLeft] = useState<number | null>(null);
  // 패널은 연 뒤에만 그려지므로, 처음 값을 저장소에서 읽어도 서버 그림과 어긋나지 않습니다.
  const [ownKey, setOwnKey] = useState<string | null>(readKey);
  const [askKey, setAskKey] = useState(false);
  const [sending, setSending] = useState(false);
  const [lastAnswered, setLastAnswered] = useState<string | null>(null);
  // 서버가 401 을 준 토큰. 같은 토큰이면 로그인 전처럼 보고 다시 로그인을 안내합니다.
  const [staleToken, setStaleToken] = useState<string | null>(null);
  // 버튼이 잠기기 전(다시 그리기 전)에 두 번 눌러도 한 번만 보내게
  const sendingRef = useRef(false);

  const token = login.token && login.token !== staleToken ? login.token : null;

  // 패널을 열고 로그인돼 있으면 남은 무료 횟수를 물어봅니다. 실패하면 숫자만 안 보입니다.
  useEffect(() => {
    if (!open || !token) return;
    const controller = new AbortController();
    fetchHelpUsage(token, controller.signal)
      .then((usage) => setFreeLeft(usage.free_left))
      .catch((error) => {
        if (error instanceof UnauthorizedError) setStaleToken(token);
      });
    return () => controller.abort();
  }, [open, token]);

  const send = useCallback(async () => {
    if (!token || sendingRef.current || !canSend(question, sending, lastAnswered)) return;
    const q = question.trim();
    sendingRef.current = true;
    setSending(true);
    try {
      const result = await askHelp(q, token, shouldSendOwnKey(ownKey, freeLeft) ? ownKey : null);
      setFreeLeft(result.free_left);
      onTurn({ ask: q, outcome: result.status, answer: result.answer });
      // 키가 이미 있는데 limit 이면(남은 횟수를 잘못 알았던 것) 다음엔 키를 보내므로 입력칸을 열지 않습니다.
      setAskKey(needsKey(result.status) && !(result.status === "limit" && ownKey));
      if (result.status === "ok") {
        setLastAnswered(q);
        setQuestion("");
      }
    } catch (error) {
      const relogin = error instanceof UnauthorizedError;
      if (relogin) setStaleToken(token);
      onTurn({ ask: q, outcome: relogin ? "relogin" : "offline" });
    } finally {
      sendingRef.current = false;
      setSending(false);
    }
  }, [token, question, sending, lastAnswered, ownKey, freeLeft, onTurn]);

  const saveKey = useCallback((text: string) => {
    const key = cleanKey(text);
    if (!key) return;
    writeKey(key);
    setOwnKey(key);
    setAskKey(false);
  }, []);

  const clearKey = useCallback(() => {
    writeKey(null);
    setOwnKey(null);
  }, []);

  const mode = helpAiMode({ configured: login.configured, checking: login.checking, token, askKey, freeLeft, hasKey: Boolean(ownKey) });

  return {
    mode,
    question,
    setQuestion,
    send,
    sending,
    canSend: canSend(question, sending, lastAnswered),
    freeLeft,
    usingOwnKey: shouldSendOwnKey(ownKey, freeLeft),
    hasKey: Boolean(ownKey),
    saveKey,
    clearKey,
    signIn: login.signIn,
    signOut: login.signOut,
  };
}
