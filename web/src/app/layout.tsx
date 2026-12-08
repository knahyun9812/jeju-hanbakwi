import type { Metadata, Viewport } from "next";
import "./globals.css";
import Link from "next/link";
import { TopNav } from "@/components/TopNav";
import { AccountButton } from "@/components/AccountButton";
import { HelpBot } from "@/components/HelpBot";
import { BRAND, PRIVACY_TEXT } from "@/lib/brand";

export const metadata: Metadata = {
  title: { default: `${BRAND.name} - ${BRAND.tagline}`, template: `%s | ${BRAND.name}` },
  description: BRAND.description,
};

export const viewport: Viewport = { themeColor: "#F26B1D" };

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="ko">
      <head>
        {/* Pretendard 글꼴. 불러오지 못하면 globals.css 의 시스템 글꼴로 대체됩니다. */}
        <link
          rel="stylesheet"
          href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/variable/pretendardvariable-dynamic-subset.min.css"
        />
      </head>
      <body className="min-h-screen antialiased">
        <header className="border-b border-line bg-surface">
          {/* 로고 + 메뉴 네 곳(홈 · 문화생활 · 특별한 제주 · 나만의 리스트) + 로그인 단추.
              네 곳은 휴대폰 폭에서 로고와 한 줄에 들어가지 않아, 좁은 화면에서는 로고 · 로그인 아래 줄에 네 칸으로 나눠 둡니다.
              (순서를 order 로 바꿔: 좁으면 로고 · 로그인 / 메뉴, 넓으면 로고 · 메뉴 · 로그인) */}
          <div className="mx-auto flex max-w-6xl flex-wrap items-center gap-y-1 px-4 pt-2 sm:h-14 sm:flex-nowrap sm:gap-2 sm:pt-0">
            <Link href="/" className="shrink-0 text-base font-black tracking-tight text-primary sm:text-lg">
              {BRAND.name}
            </Link>
            <div className="order-last w-full sm:order-none sm:ml-auto sm:w-auto">
              <TopNav />
            </div>
            <div className="ml-auto sm:ml-0">
              <AccountButton />
            </div>
          </div>
        </header>
        {/* 아래 여백을 넉넉히: 오른쪽 아래 떠 있는 도움말 버튼이 맨 아래 내용을 가리지 않게 */}
        <main className="mx-auto w-full max-w-6xl px-4 pb-24 pt-6">{children}</main>
        <footer className="mx-auto max-w-6xl px-4 pb-24 text-xs text-muted">
          <Link href="/privacy" className="underline hover:text-ink">
            {PRIVACY_TEXT.footer}
          </Link>
        </footer>
        <HelpBot />
      </body>
    </html>
  );
}
