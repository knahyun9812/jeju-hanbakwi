// 홈 화면을 하나의 세상처럼 꾸미는 바탕 그림 세 조각. 한곳에 몰아 두지 않고 화면 위 · 가운데 · 아래로 나눠 깝니다.
//  - CoverSky(표지, 맨 위): 해 · 구름(날씨), 하늘에 터지는 축제 팡파레, 전시 팔레트 · 영화 슬레이트
//  - CoverPerson(분야 3 × 3 옆): 책(문화공간)을 들고 걷는 사람, 주변에 떠다니는 음표(공연·음악). 사람이 분야를 고르는 자리
//  - CoverGround(맨 아래): 바다 · 오름 · 길, 길가의 나무(자연·야외) · 팝업 가게
// 따로 떼어 놓은 그림이 아니라 바탕이라, 색을 옅게 하고 가장자리를 하늘색 바탕으로 흐려 녹입니다(.cover-scene).
// 물건마다 그 분야 색(--genre-*)을 써서 지도 핀 · 3 × 3 칸과 같은 색으로 읽히게 했습니다.
// 세 조각 모두 예전 한 장짜리 그림(340 × 230)의 좌표를 그대로 쓰고 viewBox 로 필요한 부분만 잘라 보여 줍니다.
// 사람 · 해 · 오름은 직접 그린 도형, 나머지는 lucide 아이콘(ISC 라이선스, 출처 표기 필요 없음)입니다.
// 앱 app/lib/widgets/cover_scene.dart 가 같은 좌표로 같은 그림을 그립니다.
import { BookOpen, Clapperboard, Cloud, Music, Palette, PartyPopper, Store, TreeDeciduous, Trees } from "lucide-react";

/** 차양 줄무늬 칸 수(흰 칸 · 청록 칸 번갈아) */
const AWNING_STRIPES = 8;

type Props = { className?: string };

/** 맨 위 하늘: 해 · 구름 · 축제 팡파레 · 팔레트 · 영화 */
export function CoverSky({ className = "" }: Props) {
  return (
    // 꾸밈 그림이라 화면 낭독기는 건너뜁니다(뜻은 제목 · 소개 글이 전함).
    <svg viewBox="0 0 340 150" className={`cover-scene ${className}`} aria-hidden="true" focusable="false">
      <circle cx="296" cy="52" r="22" fill="var(--color-primary)" opacity="0.35" />
      <g opacity="0.85">
        <Cloud x={232} y={44} size={42} color="var(--color-map-sea)" strokeWidth={2.5} />
        <Cloud x={176} y={14} size={26} color="var(--color-map-sea)" strokeWidth={2.5} />
        <g className="cover-pop">
          <PartyPopper x={110} y={12} size={30} color="var(--genre-festival)" />
        </g>
        <g className="cover-pop cover-delay-2">
          <PartyPopper x={214} y={88} size={22} color="var(--genre-festival)" />
        </g>
        <Palette x={160} y={118} size={22} color="var(--genre-art)" />
        <Clapperboard x={290} y={104} size={20} color="var(--genre-film)" />
      </g>
    </svg>
  );
}

/** 분야 3 × 3 옆: 책을 들고 걷는 사람과 떠다니는 음표. 흐리지 않고 또렷하게 둡니다(.cover-clear). */
export function CoverPerson({ className = "" }: Props) {
  return (
    <svg viewBox="86 48 120 128" className={`cover-scene cover-clear ${className}`} aria-hidden="true" focusable="false">
      <g opacity="0.85">
        <g stroke="var(--color-ink)" strokeWidth="6" strokeLinecap="round" fill="none">
          <line x1="145" y1="122" x2="141" y2="146" />
          <line x1="144" y1="128" x2="131" y2="143" />
          <line x1="144" y1="128" x2="158" y2="137" />
          <line x1="141" y1="146" x2="131" y2="170" />
          <line x1="141" y1="146" x2="154" y2="168" />
        </g>
        <circle cx="147" cy="111" r="9" fill="var(--color-ink)" />
        <BookOpen x={152} y={124} size={22} color="var(--genre-space)" strokeWidth={2.5} />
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

/** 맨 아래 땅: 바다 · 오름 · 길과 길가의 나무 · 팝업 가게. 넓은 화면에서도 길이 양끝까지 이어지게 밖으로 길게 그립니다. */
export function CoverGround({ className = "" }: Props) {
  return (
    <svg
      viewBox="-30 64 400 166"
      preserveAspectRatio="xMidYMax meet"
      className={`cover-scene overflow-visible ${className}`}
      aria-hidden="true"
      focusable="false"
    >
      <g opacity="0.5">
        <rect x="-1000" y="134" width="2400" height="26" fill="var(--color-map-sea)" />
        <ellipse cx="75" cy="160" rx="115" ry="90" fill="var(--color-map-land)" />
        <ellipse cx="195" cy="160" rx="75" ry="58" fill="var(--color-map-land-high)" />
        <rect x="-1000" y="160" width="2400" height="70" fill="var(--color-line)" />
        <line x1="-1000" y1="196" x2="1400" y2="196" stroke="var(--color-surface)" strokeWidth="3" strokeDasharray="18 16" />
      </g>
      <g opacity="0.85">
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
      </g>
    </svg>
  );
}
