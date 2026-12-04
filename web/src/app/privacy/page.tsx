import type { Metadata } from "next";
import Link from "next/link";
import { PRIVACY_TEXT } from "@/lib/brand";

export const metadata: Metadata = { title: PRIVACY_TEXT.title };

/** 개인정보 처리방침 — 글은 brand.ts 의 PRIVACY_TEXT 한 곳에 있습니다(앱과 같은 글). */
export default function PrivacyPage() {
  const T = PRIVACY_TEXT;
  return (
    <article className="mx-auto max-w-2xl space-y-5">
      <header className="space-y-2">
        <h1 className="text-2xl font-black">{T.title}</h1>
        <p className="text-sm text-muted">{T.effective}</p>
        <p className="rounded-card bg-sky-top px-3 py-2 text-sm font-bold">{T.draftNote}</p>
        <p className="text-sm">{T.intro}</p>
      </header>
      {T.sections.map((s) => (
        <section key={s.h} className="space-y-1">
          <h2 className="text-base font-bold">{s.h}</h2>
          <ul className="list-disc space-y-0.5 pl-5 text-sm">
            {s.items.map((item) => (
              <li key={item}>{item}</li>
            ))}
          </ul>
        </section>
      ))}
      <Link href="/" className="inline-block text-sm font-bold text-secondary underline">
        {T.back}
      </Link>
    </article>
  );
}
