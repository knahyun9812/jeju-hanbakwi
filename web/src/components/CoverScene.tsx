// 표지 바탕 그림: 제주 거리를 걷는 사람. 책(문화공간)을 들고, 주변에 음표(공연·음악)가 떠다니고,
// 길가에 팝업 가게 · 나무(자연·야외), 하늘에 축제 팡파레 · 전시 팔레트 · 영화 슬레이트.
// 따로 떼어 놓은 그림이 아니라 표지 뒤에 깔리는 바탕이라, 색을 옅게 하고 가장자리를 하늘색 바탕으로 흐려 녹입니다(.cover-scene).
// 물건마다 그 분야 색(--genre-*)을 써서 지도 핀 · 3 × 3 칸과 같은 색으로 읽히게 하고,
// 해(귤) · 오름(초록) · 바다(파랑)는 제주 세 색으로 더 옅게 뒤에 깔았습니다.
// 사람 · 해 · 오름은 직접 그린 도형, 나머지는 lucide 아이콘(ISC 라이선스, 출처 표기 필요 없음)입니다.
// 앱 app/lib/widgets/cover_scene.dart 가 같은 좌표(340 × 230)로 같은 그림을 그립니다.
import { BookOpen, Clapperboard, Music, Palette, PartyPopper, Store, TreeDeciduous, Trees } from "lucide-react";

/** 차양 줄무늬 칸 수(흰 칸 · 청록 칸 번갈아) */
const AWNING_STRIPES = 8;

export function CoverScene({ className = "" }: { className?: string }) {
  return (
    // 꾸밈 그림이라 화면 낭독기는 건너뜁니다(뜻은 제목 · 소개 글이 전함).
    <svg viewBox="0 0 340 230" className={`cover-scene ${className}`} aria-hidden="true" focusable="false">
      {/* 뒤 풍경: 해 · 바다 · 오름 두 개 · 길. 아주 옅게 */}
      <g opacity="0.5">
        <circle cx="296" cy="52" r="22" fill="var(--color-primary)" opacity="0.6" />
        <rect x="-40" y="134" width="420" height="26" fill="var(--color-map-sea)" />
        <ellipse cx="75" cy="160" rx="115" ry="90" fill="var(--color-map-land)" />
        <ellipse cx="195" cy="160" rx="75" ry="58" fill="var(--color-map-land-high)" />
        <rect x="-40" y="160" width="420" height="70" fill="var(--color-line)" />
        <line x1="-40" y1="196" x2="380" y2="196" stroke="var(--color-surface)" strokeWidth="3" strokeDasharray="18 16" />
      </g>

      <g opacity="0.85">
        {/* 하늘: 축제 팡파레가 터지듯(살짝 커졌다 작아짐) · 전시 팔레트 · 영화 슬레이트 */}
        <g className="cover-pop">
          <PartyPopper x={54} y={4} size={34} color="var(--genre-festival)" />
        </g>
        <g className="cover-pop cover-delay-2">
          <PartyPopper x={206} y={18} size={24} color="var(--genre-festival)" />
        </g>
        <Palette x={24} y={48} size={22} color="var(--genre-art)" />
        <Clapperboard x={220} y={62} size={20} color="var(--genre-film)" />

        {/* 길가: 팝업 가게(차양 줄무늬) · 나무 */}
        <rect x="244" y="100" width="74" height="62" fill="var(--color-surface)" stroke="var(--genre-popup)" strokeWidth="2" />
        {Array.from({ length: AWNING_STRIPES }, (_, i) => (
          <rect
            key={i}
            x={240 + (82 / AWNING_STRIPES) * i}
            y="86"
            width={82 / AWNING_STRIPES}
            height="16"
            fill={i % 2 === 0 ? "var(--genre-popup)" : "var(--color-surface)"}
          />
        ))}
        <rect x="240" y="86" width="82" height="16" fill="none" stroke="var(--genre-popup)" strokeWidth="2" rx="3" />
        <Store x={263} y={118} size={32} color="var(--genre-popup)" />
        <TreeDeciduous x={8} y={124} size={38} color="var(--genre-nature)" />
        <Trees x={52} y={134} size={30} color="var(--genre-nature)" />
        <TreeDeciduous x={200} y={134} size={30} color="var(--genre-nature)" />

        {/* 걷는 사람(머리 · 몸 · 팔 · 다리)과 손에 든 책 */}
        <g stroke="var(--color-ink)" strokeWidth="6" strokeLinecap="round" fill="none">
          <line x1="145" y1="122" x2="141" y2="146" />
          <line x1="144" y1="128" x2="131" y2="143" />
          <line x1="144" y1="128" x2="158" y2="137" />
          <line x1="141" y1="146" x2="131" y2="170" />
          <line x1="141" y1="146" x2="154" y2="168" />
        </g>
        <circle cx="147" cy="111" r="9" fill="var(--color-ink)" />
        <BookOpen x={152} y={124} size={22} color="var(--genre-space)" strokeWidth={2.5} />

        {/* 사람 주변을 떠다니는 음표 */}
        <g className="cover-float">
          <Music x={96} y={76} size={20} color="var(--genre-music)" />
        </g>
        <g className="cover-float cover-delay-1">
          <Music x={150} y={58} size={24} color="var(--genre-music)" />
        </g>
        <g className="cover-float cover-delay-2">
          <Music x={182} y={96} size={16} color="var(--genre-music)" />
        </g>
      </g>
    </svg>
  );
}
