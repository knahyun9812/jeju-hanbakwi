import type { Metadata, Viewport } from "next";
import "./globals.css";
import Link from "next/link";
import { BRAND, FESTIVAL_TEXT, MARKET_TEXT } from "@/lib/brand";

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
          <div className="mx-auto flex h-14 max-w-6xl items-center justify-between px-4">
            <Link href="/" className="text-lg font-extrabold text-primary">
              {BRAND.name}
            </Link>
            <nav aria-label="주 메뉴" className="flex gap-1">
              <Link href="/markets" className="rounded-pill px-3 py-2 text-sm font-semibold hover:bg-sand">
                {MARKET_TEXT.nav}
              </Link>
              <Link href="/festivals" className="rounded-pill px-3 py-2 text-sm font-semibold hover:bg-sand">
                {FESTIVAL_TEXT.nav}
              </Link>
            </nav>
          </div>
        </header>
        <main className="mx-auto w-full max-w-6xl px-4 pb-12 pt-6">{children}</main>
      </body>
    </html>
  );
}
