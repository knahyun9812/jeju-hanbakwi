"use client";

// 관리자 AI 입력 칸: 말 → 바꿀 목록(미리보기) → 고른 줄만 적용 → 결과.
// AI 는 틀릴 수 있어서 바로 적용하지 않고, 「확인 필요」 칸(좌표 · 날짜 · 누리집)을 눈에 띄게 둡니다.
import { useState } from "react";
import { chip } from "@/components/ui";
import { useAdminAi } from "@/hooks/useAdminAi";
import { actionTitle, countResults, fieldRows } from "@/lib/adminAi";
import type { AdminAiAction } from "@/lib/api";
import { ADMIN_TEXT } from "@/lib/brand";

const t = ADMIN_TEXT.ai;
const primary = "rounded-pill bg-primary px-5 py-2 text-sm font-semibold text-white hover:bg-primary-dark disabled:opacity-50";
const secondary = "rounded-pill border border-line px-4 py-2 text-sm font-semibold hover:border-primary disabled:opacity-50";
const notice = "rounded-card border border-line bg-surface p-4 text-sm";

export function AdminAiPanel({ token }: { token: string }) {
  const [command, setCommand] = useState("");
  const ai = useAdminAi(token);
  const busy = ai.status === "planning" || ai.status === "applying";

  return (
    <div className="space-y-4">
      <p className="text-sm text-muted">{t.intro}</p>
      <form
        className="space-y-3"
        onSubmit={(event) => {
          event.preventDefault();
          void ai.ask(command);
        }}
      >
        <textarea
          className="w-full resize-y rounded-card border border-line bg-surface px-3 py-2 text-sm focus:border-primary focus:outline-none"
          rows={3}
          maxLength={500}
          value={command}
          placeholder={t.placeholder}
          aria-label={t.ask}
          onChange={(event) => setCommand(event.target.value)}
        />
        <div className="flex flex-wrap gap-2">
          {t.examples.map((example) => (
            <button key={example} type="button" className={chip(false)} onClick={() => setCommand(example)} disabled={busy}>
              {example}
            </button>
          ))}
        </div>
        <button type="submit" className={primary} disabled={busy || !command.trim()}>
          {ai.status === "planning" ? t.asking : t.ask}
        </button>
      </form>

      {ai.status === "planning" && (
        <p role="status" className={`${notice} text-muted`}>
          {t.asking}
        </p>
      )}
      {ai.status === "error" && (
        <div role="alert" className={`${notice} space-y-3 border-primary text-primary`}>
          <p>{ai.error}</p>
          <button type="button" className={secondary} onClick={() => void ai.ask(command)}>
            {ADMIN_TEXT.retry}
          </button>
        </div>
      )}
      {ai.plan && (ai.status === "preview" || ai.status === "applying") && <Preview ai={ai} />}
      {ai.status === "done" && <Results ai={ai} onAgain={() => { ai.reset(); setCommand(""); }} />}
    </div>
  );
}

type Ai = ReturnType<typeof useAdminAi>;

function Preview({ ai }: { ai: Ai }) {
  const plan = ai.plan!;
  const applying = ai.status === "applying";
  if (plan.status === "unavailable") {
    return (
      <div role="alert" className={`${notice} space-y-1`}>
        <p className="font-semibold">{t.notReady}</p>
        <p className="text-muted">{plan.summary}</p>
      </div>
    );
  }
  if (!plan.actions.length) {
    return (
      <div className={`${notice} space-y-1 text-center`}>
        {plan.summary && <p>{plan.summary}</p>}
        <p className="text-muted">{t.empty}</p>
      </div>
    );
  }
  const hasCheck = plan.actions.some((action) => action.check.length > 0);
  return (
    <section className="space-y-3" aria-label={t.previewTitle}>
      <h2 className="font-bold">{t.previewTitle}</h2>
      {plan.summary && <p className="text-sm">{plan.summary}</p>}
      {hasCheck && <p className="text-sm text-primary">{t.checkHint}</p>}
      <ul className="space-y-3">
        {plan.actions.map((action, index) => (
          <ActionCard key={index} action={action} checked={ai.selected.includes(index)} disabled={applying} onToggle={() => ai.toggle(index)} />
        ))}
      </ul>
      {ai.error && (
        <p role="alert" className="text-sm text-primary">
          {ai.error}
        </p>
      )}
      <div className="flex flex-wrap gap-2">
        <button type="button" className={primary} disabled={applying || ai.selected.length === 0} onClick={() => void ai.apply()}>
          {applying ? t.applying : t.apply(ai.selected.length)}
        </button>
        <button type="button" className={secondary} disabled={applying} onClick={ai.reset}>
          {t.cancel}
        </button>
      </div>
      {ai.selected.length === 0 && <p className="text-sm text-muted">{t.nothingSelected}</p>}
    </section>
  );
}

function ActionCard({ action, checked, disabled, onToggle }: { action: AdminAiAction; checked: boolean; disabled: boolean; onToggle: () => void }) {
  const rows = fieldRows(action);
  return (
    <li className={`space-y-2 rounded-card border bg-surface p-4 ${action.error ? "border-dashed border-line opacity-80" : checked ? "border-primary" : "border-line"}`}>
      <label className="flex items-start gap-2">
        <input type="checkbox" className="mt-1 h-4 w-4 accent-primary" checked={checked && !action.error} disabled={disabled || !!action.error} onChange={onToggle} />
        <span className="min-w-0 break-words font-semibold">{actionTitle(action)}</span>
      </label>
      {action.error && (
        <p role="alert" className="text-sm text-primary">
          {action.error}
        </p>
      )}
      {action.reason && <p className="text-sm text-muted">{action.reason}</p>}
      {rows.length > 0 && (
        <dl className="grid grid-cols-[auto_1fr] gap-x-3 gap-y-1 text-sm">
          {rows.map((row) => (
            <div key={row.key} className="contents">
              <dt className="text-muted">{row.label}</dt>
              <dd className="min-w-0 break-words">
                {row.before !== null && <span className="text-muted line-through">{row.before}</span>}
                {row.before !== null && " → "}
                <span>{row.after}</span>
                {row.check && (
                  <span className="ml-2 inline-block rounded-pill bg-primary px-2 py-0.5 text-xs font-semibold text-white">{t.checkBadge}</span>
                )}
              </dd>
            </div>
          ))}
        </dl>
      )}
    </li>
  );
}

function Results({ ai, onAgain }: { ai: Ai; onAgain: () => void }) {
  const count = countResults(ai.results);
  return (
    <section className="space-y-3" aria-label={t.resultTitle}>
      <h2 className="font-bold">
        {t.resultTitle} — {t.resultOk} {count.ok}
        {count.failed > 0 && ` · 실패 ${count.failed}`}
      </h2>
      <ul className="space-y-2">
        {ai.results.map((result, index) => (
          <li key={index} className={`${notice} ${result.ok ? "" : "border-primary"}`}>
            <span className="font-semibold">
              {result.ok ? "✓" : "✕"} {[t.ops[result.op], t.resources[result.resource], result.name].filter(Boolean).join(" · ")}
            </span>
            {result.error && <span className="block text-primary">{result.error}</span>}
          </li>
        ))}
      </ul>
      <button type="button" className={secondary} onClick={onAgain}>
        {t.again}
      </button>
    </section>
  );
}
