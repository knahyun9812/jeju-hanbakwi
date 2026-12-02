// 직접 그린 귀여운 제주도 그림(SVG 안쪽 모양들). 지도(FestivalMap)의 SVGOverlay 안에 넣어 위도 · 경도 범위에 맞춰 펼칩니다.
// 바다 → 물결 → 모래사장 → 섬(낮은 곳 · 중산간 · 한라산 둘레 세 겹) → 읍면동 경계 → 작은 섬 순서로 쌓습니다.
// 한라산 봉우리는 확대해도 크기가 같아야 해서(커지면 동 경계를 덮음) HallasanMark 로 따로 그려 핀처럼 얹습니다.
// 색은 globals.css 의 --color-map-* 토큰만 씁니다.
import { ART_HEIGHT, ART_WIDTH, HALLASAN, ISLETS, islandPath, linePath, project, type LatLng } from "@/lib/jejuArt";
import { DONG_LINES, EUPMYEON_LINES } from "@/lib/jejuRegions";

const ISLAND = islandPath();
// 읍면동 경계선은 실제 해안보다 조금 길게 만들어 두고, 손그림 섬 모양으로 잘라 냅니다(clipPath).
const EUPMYEON = EUPMYEON_LINES.map(linePath).join(" ");
const DONG = DONG_LINES.map(linePath).join(" ");
const [HX, HY] = project(HALLASAN); // 언덕 세 겹이 오므라드는 가운데

// 물결 "︶︶" 무늬를 놓을 바다 위 자리
const WAVES: LatLng[] = [
  [33.62, 126.3],
  [33.6, 126.62],
  [33.6, 127.05],
  [33.33, 127.03],
  [33.15, 126.55],
  [33.13, 126.05],
  [33.42, 126.03],
];

// 한라산 쪽으로 오므린 섬 모양을 겹쳐 그려, 가운데로 갈수록 진해지는 언덕처럼 보이게 합니다.
const shrink = (scale: number) => `translate(${HX} ${HY}) scale(${scale}) translate(${-HX} ${-HY})`;

// 선 굵기는 확대해도 그대로(화면 px)라서 크게 봐도 해안선이 뭉툭해지지 않습니다.
const FIXED = { vectorEffect: "non-scaling-stroke" as const };

function Wave({ at }: { at: LatLng }) {
  const [x, y] = project(at);
  return (
    <path
      d={`M${x - 18},${y} q6,6 12,0 q6,-6 12,0 q6,6 12,0`}
      fill="none"
      stroke="var(--color-map-wave)"
      strokeWidth={2.5}
      strokeLinecap="round"
      opacity={0.8}
      style={FIXED}
    />
  );
}

export function JejuIllustration() {
  return (
    <>
      <defs>
        <clipPath id="jeju-island-clip">
          <path d={ISLAND} />
        </clipPath>
      </defs>
      <rect width={ART_WIDTH} height={ART_HEIGHT} fill="var(--color-map-sea)" />
      {WAVES.map((at) => (
        <Wave key={at.join()} at={at} />
      ))}

      {/* 모래사장: 섬보다 굵은 선을 먼저 깔아 둘레에 띠가 생기게 합니다 */}
      <path d={ISLAND} fill="var(--color-map-beach)" stroke="var(--color-map-beach)" strokeWidth={9} strokeLinejoin="round" style={FIXED} />
      <path d={ISLAND} fill="var(--color-map-land)" stroke="var(--color-map-edge)" strokeWidth={1.5} style={FIXED} />
      <path d={ISLAND} transform={shrink(0.62)} fill="var(--color-map-land-high)" />
      <path d={ISLAND} transform={shrink(0.32)} fill="var(--color-map-land-top)" />

      {/* 읍면동 경계: 흰 점선. 동 경계는 확대했을 때만 보입니다(globals.css .map-dong-line) */}
      <g clipPath="url(#jeju-island-clip)" fill="none" stroke="#fff" strokeLinecap="round" strokeLinejoin="round">
        <path className="map-dong-line" d={DONG} strokeWidth={1} strokeDasharray="2 4" opacity={0.8} style={FIXED} />
        <path d={EUPMYEON} strokeWidth={1.8} strokeDasharray="5 4" opacity={0.95} style={FIXED} />
      </g>

      {ISLETS.map(({ name, center, radius }) => {
        const [cx, cy] = project(center);
        const [ex] = project([center[0], center[1] + radius[1]]);
        const [, ey] = project([center[0] + radius[0], center[1]]);
        return (
          <ellipse
            key={name}
            cx={cx}
            cy={cy}
            rx={ex - cx}
            ry={cy - ey}
            fill="var(--color-map-land)"
            stroke="var(--color-map-beach)"
            strokeWidth={4}
            style={FIXED}
          />
        );
      })}
    </>
  );
}

/** 한라산 봉우리 그림(동글한 산 + 하얀 눈 모자). 지도 위에 고정 크기로 얹습니다. */
export function HallasanMark({ size = 56 }: { size?: number }) {
  return (
    <svg width={size} height={size * 0.6} viewBox="-40 -30 80 48" aria-hidden="true">
      <path d="M-38,12 C-26,0 -16,-22 0,-26 C16,-22 26,0 38,12 Q0,18 -38,12 Z" fill="var(--color-map-mountain)" />
      <path d="M-12,-16 C-8,-29.5 8,-29.5 12,-16 L8,-12 L4,-15 L0,-11 L-4,-15 L-8,-12 Z" fill="#fff" />
    </svg>
  );
}
