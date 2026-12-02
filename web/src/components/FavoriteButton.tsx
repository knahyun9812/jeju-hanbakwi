"use client";

// 하트 버튼: 누르면 나만의 리스트에 담고, 한 번 더 누르면 뺍니다. 담겨 있으면 하트가 채워집니다.
// withText 면 "담기 / 담았어요" 글자도 함께(상세 화면). 색은 부르는 쪽이 분야 색으로 넘겨 줍니다.
import { Heart } from "lucide-react";
import { useFavorites } from "@/hooks/useFavorites";
import { MY_LIST_TEXT } from "@/lib/brand";

type Props = { id: string; name: string; color: string; withText?: boolean };

export function FavoriteButton({ id, name, color, withText = false }: Props) {
  const { has, toggle } = useFavorites();
  const saved = has(id);
  return (
    <button
      type="button"
      onClick={() => toggle(id)}
      aria-pressed={saved}
      aria-label={withText ? undefined : `${name} ${saved ? MY_LIST_TEXT.remove : MY_LIST_TEXT.add}`}
      className={`inline-flex shrink-0 items-center gap-1.5 rounded-pill border-2 text-sm font-bold ${
        withText ? "px-4 py-2" : "p-2"
      } ${saved ? "text-white" : "bg-surface"}`}
      style={{ borderColor: color, color: saved ? "#fff" : color, background: saved ? color : undefined }}
    >
      <Heart size={18} fill={saved ? "currentColor" : "none"} aria-hidden="true" />
      {withText && (saved ? MY_LIST_TEXT.saved : MY_LIST_TEXT.add)}
    </button>
  );
}
