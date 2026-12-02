import { describe, expect, it } from "vitest";
import { ART_BOUNDS, ART_HEIGHT, ART_WIDTH, COASTLINE, HALLASAN, islandPath, isOnIsland, isOnIslet, linePath, project, smoothPath, type LatLng } from "./jejuArt";
import { DONG_LINES, EUPMYEON_LINES, REGION_LABELS } from "./jejuRegions";
import { JEJU_MAX_BOUNDS } from "./festivalMap";

describe("좌표 → 그림 좌표 (project)", () => {
  it("그림 범위의 왼쪽 위는 0,0 · 오른쪽 아래는 가로,세로", () => {
    const [[south, west], [north, east]] = ART_BOUNDS;
    expect(project([north, west])).toEqual([0, 0]);
    const [x, y] = project([south, east]);
    expect(x).toBeCloseTo(ART_WIDTH);
    expect(y).toBeCloseTo(ART_HEIGHT);
  });
  it("북쪽일수록 위(y 가 작음), 동쪽일수록 오른쪽", () => {
    const [x1, y1] = project([33.5, 126.5]);
    const [x2, y2] = project([33.3, 126.8]);
    expect(y1).toBeLessThan(y2);
    expect(x1).toBeLessThan(x2);
  });
  it("그림은 지도를 끌 수 있는 범위보다 넓어서 끝까지 끌어도 바다가 끊기지 않는다", () => {
    expect(ART_BOUNDS[0][0]).toBeLessThan(JEJU_MAX_BOUNDS[0][0]);
    expect(ART_BOUNDS[1][1]).toBeGreaterThan(JEJU_MAX_BOUNDS[1][1]);
  });
});

describe("섬 모양", () => {
  it("둥근 선은 점마다 곡선 하나, 닫힌 모양", () => {
    const d = smoothPath([[0, 0], [10, 0], [10, 10], [0, 10]]);
    expect(d.startsWith("M0,0")).toBe(true);
    expect(d.match(/C/g)).toHaveLength(4);
    expect(d.endsWith("Z")).toBe(true);
    expect(islandPath().match(/C/g)).toHaveLength(COASTLINE.length);
  });
  it("한라산 · 제주시청 · 서귀포 시내는 섬 위, 바다와 우도는 본섬 밖", () => {
    expect(isOnIsland(HALLASAN)).toBe(true);
    expect(isOnIsland([33.4996, 126.5312])).toBe(true); // 제주시청
    expect(isOnIsland([33.2541, 126.5601])).toBe(true); // 서귀포 매일올레시장
    expect(isOnIsland([33.6, 126.5])).toBe(false); // 북쪽 바다
    expect(isOnIsland([33.506, 126.953])).toBe(false); // 우도는 작은 섬
    expect(isOnIslet([33.506, 126.953])).toBe(true);
    expect(isOnIslet([33.118, 126.267])).toBe(true); // 마라도
  });
});

describe("읍면동 경계 · 이름표", () => {
  it("해안에 닿는 경계선 끝은 손그림 섬 밖(바다)까지 나가서, 그림에서 잘라도 해안선까지 이어진다", () => {
    const all = [...EUPMYEON_LINES, ...DONG_LINES];
    // 점 p 와 선분 a-b 사이 거리(도)
    const toSegment = (p: LatLng, a: LatLng, b: LatLng) => {
      const [dx, dy] = [b[0] - a[0], b[1] - a[1]];
      const t = Math.max(0, Math.min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / (dx * dx + dy * dy || 1)));
      return Math.hypot(p[0] - (a[0] + t * dx), p[1] - (a[1] + t * dy));
    };
    // 다른 어떤 선에도 닿지 않는 끝 = 해안 쪽 끝 (안쪽 끝은 다른 경계선과 만납니다)
    const coastEnds = all.flatMap((line, i) =>
      [line[0], line[line.length - 1]].filter((p) =>
        all.every((other, j) => j === i || other.slice(1).every((q, k) => toSegment(p, other[k], q) > 0.002)),
      ),
    );
    expect(coastEnds.length).toBeGreaterThan(10);
    const stuckInside = coastEnds.filter((p) => isOnIsland(p) && !isOnIslet(p));
    expect(stuckInside).toEqual([]);
  });
  it("읍면 12곳(추자면 빼고) · 동 31곳 이름이 있고, 본섬 이름표는 손그림 섬 위에 놓인다", () => {
    const regions = REGION_LABELS.filter((l) => !l.dong);
    expect(regions.map((l) => l.name)).toContain("애월읍");
    expect(regions.map((l) => l.name)).not.toContain("추자면");
    expect(regions).toHaveLength(11);
    expect(REGION_LABELS.filter((l) => l.dong)).toHaveLength(31);
    const offIsland = REGION_LABELS.filter((l) => l.name !== "우도면" && !isOnIsland(l.at)).map((l) => l.name);
    expect(offIsland).toEqual([]);
  });
  it("경계선은 열린 선(M 으로 시작, 닫지 않음)", () => {
    const d = linePath([[33.4, 126.4], [33.45, 126.45]]);
    expect(d.startsWith("M")).toBe(true);
    expect(d).toContain(" L");
    expect(d.endsWith("Z")).toBe(false);
  });
});
