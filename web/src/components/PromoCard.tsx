// 홈에서 다른 화면으로 이어 주는 안내 카드: 아이콘 · 제목 · 한 줄 설명 · "○○ 보기"
import Link from "next/link";
import type { LucideIcon } from "lucide-react";

export function PromoCard({
  href,
  Icon,
  title,
  body,
  action,
}: {
  href: string;
  Icon: LucideIcon;
  title: string;
  body: string;
  action: string;
}) {
  return (
    <Link
      href={href}
      className="flex items-center gap-4 rounded-card border border-line bg-surface p-5 shadow-sm hover:border-primary"
    >
      <span className="rounded-pill bg-primary/10 p-3 text-primary">
        <Icon size={24} aria-hidden="true" />
      </span>
      <span className="min-w-0 flex-1">
        <span className="block font-bold">{title}</span>
        <span className="block text-sm text-muted">{body}</span>
      </span>
      <span className="shrink-0 text-sm font-semibold text-secondary">{action}</span>
    </Link>
  );
}
