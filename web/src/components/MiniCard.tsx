// 문화생활 탭의 작은 카드: 사진 + 행사 이름 + 하트만. 날짜 · 장소 · 전화 같은 자세한 것은 상세 화면에서 봅니다.
// 한 장에 위아래 두 개씩 놓여(CardDeck) 한 화면에 더 많이 훑어볼 수 있게 했습니다. 테두리는 분야 색(--genre-*).
import Link from "next/link";
import { FavoriteButton } from "./FavoriteButton";
import { FestivalPhoto } from "./FestivalPhoto";
import { detailHref } from "@/lib/festivalMap";
import type { Festival } from "@/lib/festivals";

export function MiniCard({ festival }: { festival: Festival }) {
  const color = `var(--genre-${festival.genre})`;
  const href = detailHref(festival.id);
  return (
    <article className="overflow-hidden rounded-card border-2 bg-surface shadow-sm" style={{ borderColor: color }}>
      <Link href={href} className="block p-2 pb-0" aria-label={`${festival.name} 자세히 보기`}>
        <FestivalPhoto festival={festival} wide />
      </Link>
      <div className="flex items-start justify-between gap-2 px-3 py-2">
        <h3 className="line-clamp-2 min-h-[2.75em] font-extrabold leading-snug">
          <Link href={href}>{festival.name}</Link>
        </h3>
        <FavoriteButton id={festival.id} name={festival.name} color={color} />
      </div>
    </article>
  );
}
