"use client";

// 위쪽 메뉴: 홈 · 문화생활 · 특별한 제주 · 나만의 리스트. 지금 있는 곳은 감귤색 밑줄로 표시합니다.
// 상세(/festivals/…)는 문화생활에서 열리므로 문화생활에 불이 들어옵니다(/special/… 는 특별한 제주).
// 휴대폰 폭에서는 네 칸을 똑같이 나눠 아이콘 아래 글자, 넓은 화면에서는 아이콘 옆 글자로 한 줄에 둡니다.
import Link from "next/link";
import { Heart, House, Mountain, Sparkles, type LucideIcon } from "lucide-react";
import { usePathname } from "next/navigation";
import { NAV_ITEMS } from "@/lib/brand";

/** 메뉴 아이콘. 특별한 제주는 한라산 느낌의 산(docs/plan-special-jeju.md) */
const NAV_ICONS: Record<(typeof NAV_ITEMS)[number]["href"], LucideIcon> = {
  "/": House,
  "/culture": Sparkles,
  "/special": Mountain,
  "/my": Heart,
};

function isActive(href: string, path: string): boolean {
  if (href === "/") return path === "/";
  if (href === "/culture") return path.startsWith("/culture") || path.startsWith("/festivals/");
  return path.startsWith(href);
}

export function TopNav() {
  const path = usePathname();
  return (
    <nav aria-label="주 메뉴" className="grid grid-cols-4 sm:flex sm:gap-1">
      {NAV_ITEMS.map(({ href, label }) => {
        const active = isActive(href, path);
        const Icon = NAV_ICONS[href];
        return (
          <Link
            key={href}
            href={href}
            aria-current={active ? "page" : undefined}
            className={`flex flex-col items-center gap-0.5 whitespace-nowrap border-b-2 px-1 py-1.5 text-xs font-bold sm:flex-row sm:gap-1.5 sm:px-3 sm:text-sm ${
              active ? "border-primary text-ink" : "border-transparent text-muted hover:text-ink"
            }`}
          >
            <Icon size={18} aria-hidden="true" className={active ? "text-primary" : undefined} />
            {label}
          </Link>
        );
      })}
    </nav>
  );
}
