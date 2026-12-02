"use client";

// 위쪽 메뉴: 홈 · 문화생활 · 나만의 리스트. 지금 있는 곳은 감귤색 밑줄로 표시합니다.
// 상세(/festivals/…)는 문화생활에서 열리므로 문화생활에 불이 들어옵니다.
import Link from "next/link";
import { usePathname } from "next/navigation";
import { NAV_ITEMS } from "@/lib/brand";

function isActive(href: string, path: string): boolean {
  if (href === "/") return path === "/";
  if (href === "/culture") return path.startsWith("/culture") || path.startsWith("/festivals/");
  return path.startsWith(href);
}

export function TopNav() {
  const path = usePathname();
  return (
    <nav aria-label="주 메뉴" className="flex gap-0.5 sm:gap-1">
      {NAV_ITEMS.map(({ href, label }) => {
        const active = isActive(href, path);
        return (
          <Link
            key={href}
            href={href}
            aria-current={active ? "page" : undefined}
            className={`whitespace-nowrap border-b-2 px-2 py-1.5 text-sm font-bold sm:px-3 ${
              active ? "border-primary text-ink" : "border-transparent text-muted hover:text-ink"
            }`}
          >
            {label}
          </Link>
        );
      })}
    </nav>
  );
}
