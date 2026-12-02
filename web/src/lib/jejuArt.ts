// 홈 "제주 문화생활 지도"의 일러스트(직접 그린 제주도)에 쓰는 좌표와 계산.
// 지도 타일 대신 귀여운 그림을 쓰려고, 해안을 큰 지점 37곳으로만 따라 그린 뒤 둥글게 이어 붙입니다.
// 그림 안의 좌표는 지도(Leaflet)와 같은 메르카토르 방식으로 바꿔서, 행사 핀이 그림 위 제자리에 꽂힙니다.
import { JEJU_MAX_BOUNDS } from "./festivalMap";
import { REGION_LABELS } from "./jejuRegions";

export type LatLng = [number, number];

/**
 * 그림이 덮는 범위. 지도를 끌 수 있는 범위(JEJU_MAX_BOUNDS)보다 넉넉히 넓혀서,
 * 세로로 긴 휴대폰 화면에서도 위아래가 회색으로 비지 않고 바다가 이어집니다. (넓힌 곳엔 바다만 그립니다)
 */
export const ART_BOUNDS: [LatLng, LatLng] = [
  [JEJU_MAX_BOUNDS[0][0] - 0.5, JEJU_MAX_BOUNDS[0][1] - 0.6],
  [JEJU_MAX_BOUNDS[1][0] + 0.5, JEJU_MAX_BOUNDS[1][1] + 0.6],
];

/**
 * 제주도 해안 — 제주항에서 시작해 시계 방향(동쪽 → 남쪽 → 서쪽)으로 한 바퀴.
 * 귀여운 그림용이라 작은 굴곡은 일부러 뺐습니다. 지명은 고칠 때 찾기 쉽게 적어 둡니다.
 */
export const COASTLINE: LatLng[] = [
  [33.519, 126.525], // 제주항 · 탑동
  [33.522, 126.548], // 사라봉
  [33.531, 126.588], // 삼양
  [33.546, 126.636], // 조천
  [33.549, 126.668], // 함덕
  [33.559, 126.703], // 북촌
  [33.564, 126.756], // 김녕
  [33.561, 126.797], // 월정
  [33.533, 126.852], // 세화 · 평대
  [33.503, 126.899], // 종달
  [33.474, 126.922], // 성산 (목)
  [33.466, 126.945], // 성산일출봉
  [33.448, 126.932], // 성산 남쪽 · 광치기
  [33.402, 126.902], // 온평 · 신산
  [33.338, 126.868], // 신천
  [33.322, 126.84], // 표선
  [33.276, 126.72], // 남원
  [33.269, 126.66], // 위미
  [33.238, 126.612], // 쇠소깍 · 보목
  [33.237, 126.565], // 서귀포항
  [33.232, 126.515], // 법환
  [33.222, 126.475], // 강정
  [33.238, 126.41], // 중문
  [33.233, 126.36], // 대평
  [33.232, 126.333], // 화순
  [33.197, 126.29], // 송악산
  [33.207, 126.25], // 모슬포
  [33.228, 126.213], // 대정 · 일과리
  [33.294, 126.158], // 수월봉 · 고산
  [33.346, 126.168], // 신창
  [33.394, 126.232], // 협재 · 금능
  [33.418, 126.263], // 한림
  [33.441, 126.29], // 귀덕
  [33.468, 126.309], // 애월
  [33.488, 126.4], // 하귀
  [33.503, 126.455], // 이호 · 외도
  [33.514, 126.482], // 도두 (제주공항 북쪽)
];

/** 둘레의 작은 섬: 가운데와 반지름(위도 · 경도 단위). 동그란 섬으로 그립니다. */
export const ISLETS: { name: string; center: LatLng; radius: [number, number] }[] = [
  { name: "우도", center: [33.505, 126.954], radius: [0.016, 0.019] },
  { name: "비양도", center: [33.409, 126.226], radius: [0.005, 0.006] },
  { name: "차귀도", center: [33.309, 126.143], radius: [0.004, 0.006] },
  { name: "가파도", center: [33.169, 126.272], radius: [0.006, 0.007] },
  { name: "마라도", center: [33.118, 126.267], radius: [0.004, 0.004] },
];

/** 한라산 꼭대기(백록담) */
export const HALLASAN: LatLng = [33.362, 126.533];

/**
 * 이름표 종류 — 글자 크기와 "언제 보이는지"가 다릅니다(globals.css 의 .map-label--*).
 *  - city: 시 이름(섬 위는 핀이 빽빽해서 바다에 둠) · place: 마라도 (한라산 이름은 산 표시 안에 붙어 있음)
 *  - region: 읍 · 면 · district: "제주시 동지역"처럼 동을 묶은 이름(확대하면 숨김) · dong: 동 이름(확대해야 보임)
 */
export type LabelKind = "city" | "place" | "region" | "district" | "dong";

/** 확대가 이 단계 이상이면 동 경계선 · 동 이름을 보여 주고, 동지역 묶음 이름은 숨깁니다. */
export const DONG_ZOOM = 11;

/** 그림 위에 얹는 이름표(크기가 늘 같도록 지도 쪽에서 글자 표시로 그립니다). */
export const MAP_LABELS: { text: string; at: LatLng; kind: LabelKind }[] = [
  { text: "제주시", at: [33.585, 126.3], kind: "city" },
  { text: "서귀포시", at: [33.175, 126.56], kind: "city" },
  { text: "마라도", at: [33.1, 126.31], kind: "place" },
  { text: "제주시 동지역", at: [33.44, 126.55], kind: "district" },
  { text: "서귀포시 동지역", at: [33.29, 126.5], kind: "district" },
  ...REGION_LABELS.map(({ name, at, dong }) => ({ text: name, at, kind: (dong ? "dong" : "region") as LabelKind })),
];

// --- 좌표 → 그림 좌표 ---

/** 그림 가로 크기(그림 단위). 세로는 메르카토르 비율에 맞춰 계산합니다. */
export const ART_WIDTH = 1000;

const rad = (deg: number) => (deg * Math.PI) / 180;
const mercator = (lat: number) => Math.log(Math.tan(Math.PI / 4 + rad(lat) / 2));

const [[SOUTH, WEST], [NORTH, EAST]] = ART_BOUNDS;

/** 그림 세로 크기. 지도와 같은 방식(메르카토르)이라 섬이 찌그러지지 않습니다. */
export const ART_HEIGHT = (ART_WIDTH * (mercator(NORTH) - mercator(SOUTH))) / rad(EAST - WEST);

/** 위도 · 경도 → 그림 안의 [x, y] (왼쪽 위가 0, 0) */
export function project([lat, lng]: LatLng): [number, number] {
  const x = ((lng - WEST) / (EAST - WEST)) * ART_WIDTH;
  const y = ((mercator(NORTH) - mercator(lat)) / (mercator(NORTH) - mercator(SOUTH))) * ART_HEIGHT;
  return [x, y];
}

const round = (n: number) => Math.round(n * 10) / 10;

/**
 * 점들을 지나는 닫힌 둥근 선(SVG path 글).
 * 캣멀-롬 곡선: 이웃한 점을 보고 부드럽게 꺾어서, 꼭짓점 37개짜리 다각형이 동글동글한 섬이 됩니다.
 */
export function smoothPath(points: [number, number][]): string {
  const n = points.length;
  const at = (i: number) => points[(i + n) % n];
  let d = `M${round(points[0][0])},${round(points[0][1])}`;
  for (let i = 0; i < n; i++) {
    const [p0, p1, p2, p3] = [at(i - 1), at(i), at(i + 1), at(i + 2)];
    const c1 = [p1[0] + (p2[0] - p0[0]) / 6, p1[1] + (p2[1] - p0[1]) / 6];
    const c2 = [p2[0] - (p3[0] - p1[0]) / 6, p2[1] - (p3[1] - p1[1]) / 6];
    d += ` C${round(c1[0])},${round(c1[1])} ${round(c2[0])},${round(c2[1])} ${round(p2[0])},${round(p2[1])}`;
  }
  return `${d} Z`;
}

/** 점들을 잇는 열린 선(경계선용 SVG path 글). 경계는 실제 모양 그대로 곧게 잇습니다. */
export function linePath(points: LatLng[]): string {
  return points
    .map((p, i) => {
      const [x, y] = project(p);
      return `${i === 0 ? "M" : "L"}${round(x)},${round(y)}`;
    })
    .join(" ");
}

/** 제주도 본섬 그림(path 글) */
export function islandPath(): string {
  return smoothPath(COASTLINE.map(project));
}

/** 점이 해안선 안(본섬 위)에 있는지 — 핀이 바다에 빠지지 않았는지 시험할 때 씁니다. */
export function isOnIsland([lat, lng]: LatLng): boolean {
  let inside = false;
  for (let i = 0, j = COASTLINE.length - 1; i < COASTLINE.length; j = i++) {
    const [ai, bi] = COASTLINE[i];
    const [aj, bj] = COASTLINE[j];
    if (ai > lat !== aj > lat && lng < ((bj - bi) * (lat - ai)) / (aj - ai) + bi) inside = !inside;
  }
  return inside;
}

/** 점이 둘레 작은 섬 위에 있는지 */
export function isOnIslet([lat, lng]: LatLng): boolean {
  return ISLETS.some(({ center, radius }) => ((lat - center[0]) / radius[0]) ** 2 + ((lng - center[1]) / radius[1]) ** 2 <= 1);
}
