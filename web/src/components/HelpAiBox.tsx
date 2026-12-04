"use client";

// 도움말 패널 아래 「AI 자유 질문」 칸. 상태(로그인 · 키 · 보내는 중)는 hooks/useHelpAi.ts 가 갖고, 여기는 그리기만 합니다.
// mode: off(로그인 설정 없음) · checking · login · key(본인 Gemini 키 입력) · ask(질문 입력)
import { useState, type FormEvent } from "react";
import { LogIn, Send } from "lucide-react";
import type { useHelpAi } from "@/hooks/useHelpAi";
import { useConsent } from "@/hooks/useConsent";
import { ConsentDialog } from "./ConsentDialog";
import { HELP_TEXT } from "@/lib/brand";
import { QUESTION_MAX, questionProblem } from "@/lib/helpAi";

const T = HELP_TEXT.ai;
const smallBtn = "rounded-pill px-3 py-1.5 text-xs font-bold disabled:opacity-40";

export function HelpAiBox({ ai }: { ai: ReturnType<typeof useHelpAi> }) {
  if (ai.mode === "off") return <p className="text-xs text-muted">{T.loginOff}</p>;
  if (ai.mode === "checking") return <p className="text-xs text-muted">{T.checking}</p>;
  if (ai.mode === "login") return <LoginButton signIn={ai.signIn} />;
  if (ai.mode === "key") return <KeyForm ai={ai} />;
  return <AskForm ai={ai} />;
}

/** 로그인 버튼. 개인정보 수집 · 이용에 아직 동의하지 않았으면 동의 창부터 띄웁니다. */
function LoginButton({ signIn }: { signIn: () => void }) {
  const consent = useConsent();
  const [asking, setAsking] = useState(false);
  if (asking) {
    return (
      <ConsentDialog
        onCancel={() => setAsking(false)}
        onAgree={() => {
          consent.agree();
          signIn();
        }}
      />
    );
  }
  return (
    <div className="space-y-1.5">
      <button
        type="button"
        onClick={() => (consent.agreed ? signIn() : setAsking(true))}
        className="flex w-full items-center justify-center gap-2 rounded-pill bg-primary px-4 py-2 text-sm font-bold text-white hover:bg-primary-dark"
      >
        <LogIn size={16} aria-hidden="true" />
        {T.login}
      </button>
      <p className="text-xs text-muted">{T.loginWhy}</p>
    </div>
  );
}

function AskForm({ ai }: { ai: ReturnType<typeof useHelpAi> }) {
  const tooLong = questionProblem(ai.question) === "long";
  const onSubmit = (e: FormEvent) => {
    e.preventDefault();
    void ai.send();
  };
  return (
    <form onSubmit={onSubmit} className="space-y-1.5">
      <div className="flex gap-2">
        <input
          value={ai.question}
          onChange={(e) => ai.setQuestion(e.target.value)}
          placeholder={T.placeholder}
          aria-label={T.placeholder}
          readOnly={ai.sending} // disabled 면 포커스가 빠져 답을 받은 뒤 바로 이어 쓰기 어려움
          className="min-w-0 flex-1 rounded-pill border border-line bg-surface px-3 py-2 text-sm focus:border-primary focus:outline-none"
        />
        <button
          type="submit"
          disabled={!ai.canSend}
          aria-label={T.send}
          className="flex shrink-0 items-center gap-1 rounded-pill bg-primary px-3 py-2 text-sm font-bold text-white hover:bg-primary-dark disabled:opacity-40"
        >
          <Send size={16} aria-hidden="true" />
          <span className="hidden sm:inline">{T.send}</span>
        </button>
      </div>
      <div className="flex items-center justify-between gap-2 text-xs text-muted">
        <span className={tooLong ? "font-bold text-primary-dark" : undefined}>
          {tooLong
            ? T.tooLong
            : ai.usingOwnKey && ai.hasKey
              ? T.ownKeyInUse
              : ai.freeLeft !== null
                ? T.freeLeft(ai.freeLeft)
                : `${ai.question.trim().length}/${QUESTION_MAX}`}
        </span>
        <span className="flex shrink-0 gap-2">
          {ai.hasKey && (
            <button type="button" onClick={ai.clearKey} className="underline hover:text-ink">
              {T.keyClear}
            </button>
          )}
          <button type="button" onClick={ai.signOut} className="underline hover:text-ink">
            {T.logout}
          </button>
        </span>
      </div>
    </form>
  );
}

function KeyForm({ ai }: { ai: ReturnType<typeof useHelpAi> }) {
  const [text, setText] = useState("");
  const onSubmit = (e: FormEvent) => {
    e.preventDefault();
    ai.saveKey(text);
    setText("");
  };
  return (
    <form onSubmit={onSubmit} className="space-y-1.5 rounded-card bg-sand p-3">
      <p className="flex items-center justify-between gap-2 text-sm font-bold">
        {T.keyTitle}
        {ai.freeLeft !== null && <span className="text-xs font-medium text-muted">{T.freeLeft(ai.freeLeft)}</span>}
      </p>
      <p className="text-xs">
        {T.keyHow}{" "}
        <a href={T.keyGetUrl} target="_blank" rel="noopener noreferrer" className="font-bold text-secondary underline">
          {T.keyGet} →
        </a>
      </p>
      <div className="flex gap-2">
        <input
          type="password"
          autoComplete="off"
          value={text}
          onChange={(e) => setText(e.target.value)}
          placeholder={T.keyPlaceholder}
          aria-label={T.keyTitle}
          className="min-w-0 flex-1 rounded-pill border border-line bg-surface px-3 py-2 text-sm focus:border-primary focus:outline-none"
        />
        <button type="submit" disabled={!text.trim()} className={`${smallBtn} bg-primary text-white`}>
          {T.keySave}
        </button>
      </div>
      <div className="flex items-center justify-between gap-2">
        <p className="text-xs text-muted">{T.keyNote}</p>
        {ai.hasKey && (
          <button type="button" onClick={ai.clearKey} className={`${smallBtn} shrink-0 border border-line text-muted`}>
            {T.keyClear}
          </button>
        )}
      </div>
    </form>
  );
}
