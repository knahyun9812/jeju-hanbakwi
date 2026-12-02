import { describe, expect, it } from "vitest";
import { ART_BOUNDS, ART_HEIGHT, ART_WIDTH, COASTLINE, HALLASAN, islandPath, isOnIsland, isOnIslet, project, smoothPath } from "./jejuArt";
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
