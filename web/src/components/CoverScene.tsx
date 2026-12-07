// 홈 화면을 하나의 세상처럼 꾸미는 바탕 그림 세 조각. 한곳에 몰아 두지 않고 화면 위 · 가운데 · 아래로 나눠 깝니다.
//  - CoverSky(표지, 맨 위): 해 · 구름(날씨), 하늘에 터지는 축제 팡파레, 전시 팔레트 · 영화 슬레이트, 체험 카메라 · 신화 가면
//  - CoverPerson(분야 3 × 3 옆): 책(문화공간)을 들고 걷는 사람, 주변에 떠다니는 음표(공연·음악). 사람이 분야를 고르는 자리
//  - CoverGround(맨 아래): 바다 · 오름 · 구불구불한 올레길(파랑 · 주황 리본), 나무(자연·야외) · 팝업 가게 · 옛 건물(전통·역사)
//    + 특별한 제주 칸 그림(파도 · 산 · 발자국 · 장바구니 · 국그릇)을 그 칸 색(--local-*)으로
// 그림은 흐리지 않고 또렷하게 두고, 바탕색(globals.css 의 body 그라데이션: 위 귤빛 → 하늘 → 아래 연초록)이 세상을 이어 줍니다.
// 물건마다 그 분야 색(--genre-*)을 써서 지도 핀 · 3 × 3 칸과 같은 색으로 읽히게 했습니다.
// 세 조각 모두 예전 한 장짜리 그림(340 × 230)의 좌표를 그대로 쓰고 viewBox 로 필요한 부분만 잘라 보여 줍니다.
// 사람 · 해 · 오름은 직접 그린 도형, 나머지는 lucide 아이콘(ISC 라이선스, 출처 표기 필요 없음)입니다.
// 앱 app/lib/widgets/cover_scene.dart 가 같은 좌표로 같은 그림을 그립니다.
import {
  BookOpen,
  Camera,
  Clapperboard,
  Cloud,
  Drama,
  Footprints,
  Landmark,
  Mountain,
  Music,
  Palette,
  PartyPopper,
  ShoppingBasket,
  Soup,
  Store,
  TreeDeciduous,
  Trees,
  Waves,
} from "lucide-react";

type Props = { className?: string };

/** 맨 위 하늘: 해 · 구름 · 축제 팡파레 · 팔레트 · 영화 */
export function CoverSky({ className = "" }: Props) {
  return (
    // 꾸밈 그림이라 화면 낭독기는 건너뜁니다(뜻은 제목 · 소개 글이 전함).
    <svg viewBox="0 0 340 150" className={`cover-scene ${className}`} aria-hidden="true" focusable="false">
      <circle cx="296" cy="52" r="22" fill="var(--color-primary)" />
      <g>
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
        {/* 체험·취미는 가위 대신 여행 체험 느낌의 카메라 */}
        <Camera x={238} y={8} size={22} color="var(--genre-hobby)" />
        <Drama x={62} y={4} size={22} color="var(--local-myth)" />
      </g>
    </svg>
  );
}

/** 분야 3 × 3 옆: 책을 들고 걷는 사람과 머리 위로 떠다니는 음표. 3 × 3 과 나란히 서도록 세로로 긴 칸(90 × 168) */
export function CoverPerson({ className = "" }: Props) {
  return (
    <svg viewBox="100 10 90 168" className={`cover-scene ${className}`} aria-hidden="true" focusable="false">
      <g>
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
          <Music x={104} y={52} size={20} color="var(--genre-music)" />
        </g>
        <g className="cover-float cover-delay-1">
          <Music x={146} y={22} size={24} color="var(--genre-music)" />
        </g>
        <g className="cover-float cover-delay-2">
          <Music x={166} y={72} size={16} color="var(--genre-music)" />
        </g>
      </g>
    </svg>
  );
}

/** 맨 아래 땅: 바다 · 오름 · 올레길과 나무 · 팝업 가게. 넓은 화면에서도 땅 · 길이 양끝까지 이어지게 밖으로 길게 그립니다. */
export function CoverGround({ className = "" }: Props) {
  return (
    <svg
      viewBox="-30 64 400 166"
      preserveAspectRatio="xMidYMax meet"
      className={`cover-scene overflow-visible ${className}`}
      aria-hidden="true"
      focusable="false"
    >
      <g>
        <rect x="-1000" y="134" width="2400" height="26" fill="var(--color-map-sea)" />
        <ellipse cx="75" cy="160" rx="115" ry="90" fill="var(--color-map-land)" />
        <ellipse cx="195" cy="160" rx="75" ry="58" fill="var(--color-map-land-high)" />
        <rect x="-1000" y="160" width="2400" height="70" fill="var(--color-map-land)" />
        {/* 올레길: 반듯한 도로 대신 구불구불한 흙길 */}
        <path
          d="M -1000 214 L -40 214 C 30 214 60 186 130 190 S 230 218 300 200 S 360 186 380 186 L 1400 186"
          fill="none"
          stroke="var(--color-olle-path)"
          strokeWidth="12"
          strokeLinecap="round"
        />
        {/* 올레길 표시: 길가 기둥에 묶은 파랑 · 주황 리본 */}
        {[
          [96, 186],
          [316, 180],
        ].map(([x, y]) => (
          <g key={x}>
            <line x1={x} y1={y} x2={x} y2={y - 18} stroke="var(--color-ink)" strokeWidth="1.5" />
            <rect x={x} y={y - 18} width="9" height="3" fill="var(--color-olle-blue)" />
            <rect x={x} y={y - 14} width="9" height="3" fill="var(--color-primary)" />
          </g>
        ))}
      </g>
      <g>
        {/* 팝업 가게는 다른 물건처럼 아이콘 하나로 */}
        {/* 바다 위로 보이지 않게, 올레길 바로 옆 길가에 둡니다 */}
        <Store x={222} y={158} size={36} color="var(--genre-popup)" />
        <TreeDeciduous x={8} y={124} size={38} color="var(--genre-nature)" />
        <Trees x={52} y={134} size={30} color="var(--genre-nature)" />
        <TreeDeciduous x={174} y={134} size={30} color="var(--genre-nature)" />
        <Landmark x={262} y={166} size={26} color="var(--genre-heritage)" />
        {/* 특별한 제주 칸: 바다엔 파도, 오름 꼭대기엔 산, 올레길 위엔 발자국, 길가엔 장바구니(오일장) · 국그릇(향토음식) */}
        <Waves x={300} y={135} size={22} color="var(--local-beach)" />
        <Mountain x={180} y={100} size={26} color="var(--local-oreum)" />
        <Footprints x={146} y={194} size={18} color="var(--local-olle)" />
        <ShoppingBasket x={-18} y={170} size={24} color="var(--local-market)" />
        <Soup x={50} y={172} size={22} color="var(--local-food)" />
      </g>
    </svg>
  );
}
