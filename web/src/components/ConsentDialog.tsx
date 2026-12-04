"use client";

// 구글 로그인 전에 띄우는 「개인정보 수집 · 이용 동의」 창. 필수 체크를 해야 「동의하고 구글로 로그인」이 눌립니다.
// 처리방침 전문은 새 탭(/privacy)으로 열어, 보던 도움말 대화가 사라지지 않게 합니다.
import { useState } from "react";
import Link from "next/link";
import { PRIVACY_TEXT } from "@/lib/brand";

const T = PRIVACY_TEXT.consent;

export function ConsentDialog({ onAgree, onCancel }: { onAgree: () => void; onCancel: () => void }) {
  const [checked, setChecked] = useState(false);
  return (
    <div role="dialog" aria-modal="true" aria-labelledby="consent-title" className="space-y-2 rounded-card border border-line bg-sky-top p-3">
      <p id="consent-title" className="text-sm font-bold">
        {T.title}
      </p>
      <dl className="space-y-1 text-xs">
        {T.rows.map(([k, v]) => (
          <div key={k} className="flex gap-2">
            <dt className="w-16 shrink-0 font-bold text-muted">{k}</dt>
            <dd>{v}</dd>
          </div>
        ))}
      </dl>
      <p className="text-xs text-muted">{T.refuse}</p>
      <label className="flex items-center gap-2 text-sm font-bold">
        <input type="checkbox" checked={checked} onChange={(e) => setChecked(e.target.checked)} className="h-4 w-4 accent-primary" />
        {T.check}
      </label>
      <Link href="/privacy" target="_blank" className="block text-xs font-bold text-secondary underline">
        {T.policyLink} →
      </Link>
      <div className="flex gap-2">
        <button type="button" onClick={onCancel} className="flex-1 rounded-pill border border-line bg-surface px-3 py-2 text-sm font-bold text-muted">
          {T.cancel}
        </button>
        <button
          type="button"
          disabled={!checked}
          onClick={onAgree}
          className="flex-[2] rounded-pill bg-primary px-3 py-2 text-sm font-bold text-white hover:bg-primary-dark disabled:opacity-40"
        >
          {T.agree}
        </button>
      </div>
    </div>
  );
}
