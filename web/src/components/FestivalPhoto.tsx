"use client";
// 카드 맨 위 사진. 사진 주소가 없거나 불러오지 못하면(인터넷 끊김, 사진 서버 오류)
// docs/design.md 의 "대체 그림"(분류별 그라데이션 + 픽토그램)으로 바꿔 그려서 카드가 깨지지 않게 합니다.
import Image from "next/image";
import { useState } from "react";
import { FESTIVAL_ICONS } from "./festivalIcons";
import { isPoster, type Festival } from "@/lib/festivals";

function Fallback({ festival }: { festival: Festival }) {
  const { tags } = festival;
  // 팝업 = 틸 + 감귤, 전시 = 모래 + 틸, 바다 = 틸, 공연 = 차콜 바탕 + 주황, 그 밖 = 오렌지·모래
  const tone = tags.includes("전시")
    ? "from-sky to-secondary/25 text-secondary"
    : tags.includes("팝업")
    ? "from-secondary/35 to-primary/20 text-secondary"
    : tags.includes("바다")
      ? "from-secondary/25 to-secondary/5 text-secondary"
      : tags.includes("공연")
        ? "from-ink/80 to-primary/60 text-sky"
        : "from-primary/25 to-sky text-primary";
  const Icon = FESTIVAL_ICONS[festival.icon];
  return (
    <div className={`flex h-full w-full items-center justify-center bg-linear-to-br ${tone}`}>
      <Icon size={44} strokeWidth={1.4} aria-hidden="true" />
    </div>
  );
}

/** wide: 작은 카드(MiniCard)용 낮은 16:9 칸. 한 장에 두 카드가 휴대폰 한 화면에 들어가게 */
export function FestivalPhoto({ festival, wide = false }: { festival: Festival; wide?: boolean }) {
  const [failed, setFailed] = useState(false);
  const { image } = festival;
  // 세로 포스터는 4:3 칸에 자르면 글자가 잘려서, 모래색 바탕 위에 통째로(contain) 놓습니다.
  const poster = isPoster(festival);
  return (
    <div className={`relative ${wide ? "aspect-video" : "aspect-[4/3]"} overflow-hidden rounded-card bg-sky`}>
      {image && !failed ? (
        // unoptimized: 사진 서버(Wikimedia · 제주도청)의 작은 판을 그대로 받습니다. Vercel 이 다시 줄이지 않아 설정이 단순합니다.
        <Image
          src={image.src}
          alt={image.alt}
          fill
          unoptimized
          sizes="(min-width: 1024px) 25vw, (min-width: 640px) 50vw, 100vw"
          className={poster ? "object-contain" : "object-cover"}
          onError={() => setFailed(true)}
        />
      ) : (
        <Fallback festival={festival} />
      )}
    </div>
  );
}
