"use client";

// 도움말 챗봇: 모든 화면 오른쪽 아래 떠 있는 버튼 → 누르면 대화 패널.
// 정해 둔 답(lib/brand.ts 의 HELP_TEXT)과, 아래 칸(HelpAiBox)에서 직접 물은 AI 답을 한 줄에 보여 줍니다. 휴대폰 폭에서는 아래에서 올라오는 창, 넓은 화면에서는 버튼 위 작은 창.
import { useEffect, useRef } from "react";
import Link from "next/link";
import { BotMessageSquare, X } from "lucide-react";
import { useHelpAi } from "@/hooks/useHelpAi";
import { useHelpBot } from "@/hooks/useHelpBot";
import { HelpAiBox } from "./HelpAiBox";
import { HELP_TEXT } from "@/lib/brand";
import type { HelpStatus } from "@/lib/helpBot";

/** 답 옆 상태 배지: 있는 기능 · 일부 · 준비 중을 색으로도 구분 */
const STATUS_CLASS: Record<HelpStatus, string> = {
  ready: "bg-secondary/10 text-secondary",
  partial: "bg-primary/10 text-primary-dark",
  soon: "bg-line text-muted",
};

export function HelpBot() {
  const bot = useHelpBot();
  const ai = useHelpAi(bot.open, bot.addTurn);
  const listRef = useRef<HTMLDivElement>(null);
  const { open, close } = bot;

  // 새 말풍선이 생기면 맨 아래로(대화창처럼)
  useEffect(() => {
    listRef.current?.scrollTo({ top: listRef.current.scrollHeight, behavior: "smooth" });
  }, [bot.thread, open, ai.sending]);

  // Esc 로 닫기
  useEffect(() => {
    if (!open) return;
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && close();
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [open, close]);

  return (
    <>
      {open && (
        <section
          role="dialog"
          aria-label={HELP_TEXT.title}
          className="fixed inset-x-0 bottom-0 z-[1100] flex max-h-[80vh] flex-col rounded-t-card border border-line bg-surface shadow-xl sm:inset-x-auto sm:bottom-24 sm:right-4 sm:max-h-[70vh] sm:w-96 sm:rounded-card"
        >
          <header className="flex items-center justify-between border-b border-line px-4 py-3">
            <h2 className="flex items-center gap-2 text-sm font-bold">
              <BotMessageSquare size={18} aria-hidden="true" className="text-primary" />
              {HELP_TEXT.title}
            </h2>
            <button type="button" onClick={close} aria-label={HELP_TEXT.close} className="rounded-pill p-1 text-muted hover:text-ink">
              <X size={20} aria-hidden="true" />
            </button>
          </header>

          <div ref={listRef} aria-live="polite" className="flex-1 space-y-2 overflow-y-auto px-4 py-3">
            {bot.thread.map((m, i) =>
              m.from === "me" ? (
                <p key={i} className="ml-auto w-fit max-w-[85%] rounded-card bg-primary px-3 py-2 text-sm text-white">
                  {m.text}
                </p>
              ) : (
                <div key={i} className="w-fit max-w-[90%] space-y-1.5 rounded-card bg-sky px-3 py-2 text-sm">
                  {m.ai && (
                    <span className="inline-block rounded-pill bg-secondary/10 px-2 py-0.5 text-xs font-bold text-secondary">
                      {HELP_TEXT.ai.label}
                    </span>
                  )}
                  {m.status && (
                    <span className={`inline-block rounded-pill px-2 py-0.5 text-xs font-bold ${STATUS_CLASS[m.status]}`}>
                      {HELP_TEXT.status[m.status]}
                    </span>
                  )}
                  <p>{m.text}</p>
                  {m.link && (
                    <Link href={m.link.href} onClick={close} className="inline-block font-bold text-secondary underline">
                      {m.link.label} {HELP_TEXT.go} →
                    </Link>
                  )}
                </div>
              ),
            )}
            {ai.sending && (
              <p className="w-fit animate-pulse rounded-card bg-sky px-3 py-2 text-sm text-muted">{HELP_TEXT.ai.sending}</p>
            )}
          </div>

          <div className="space-y-2 border-t border-line px-4 py-3">
            <div className="flex flex-wrap gap-1.5">
              {bot.choices.map((c) => (
                <button
                  key={c.label}
                  type="button"
                  onClick={() => bot.choose(c.pick)}
                  className={`rounded-pill border px-3 py-1.5 text-left text-xs font-medium ${
                    c.pick.topic === null ? "border-line text-muted hover:text-ink" : "border-primary/40 text-ink hover:border-primary"
                  }`}
                >
                  {c.label}
                </button>
              ))}
            </div>
            <HelpAiBox ai={ai} />
          </div>
        </section>
      )}

      <button
        type="button"
        onClick={bot.toggle}
        aria-expanded={open}
        aria-label={open ? HELP_TEXT.close : HELP_TEXT.open}
        className={`fixed bottom-4 right-4 z-[1100] h-14 w-14 items-center justify-center rounded-pill bg-primary text-white shadow-lg hover:bg-primary-dark ${
          open ? "hidden sm:flex" : "flex"
        }`}
      >
        {open ? <X size={24} aria-hidden="true" /> : <BotMessageSquare size={26} aria-hidden="true" />}
      </button>
    </>
  );
}
