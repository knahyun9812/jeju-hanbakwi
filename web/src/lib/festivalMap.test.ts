import { describe, expect, it } from "vitest";
import { FESTIVALS, type Festival } from "./festivals";
import { JEJU_BOUNDS, countByStatus, festivalPins, pinStatus } from "./festivalMap";

const make = (id: string, months: number[]): Festival => ({
  id,
  name: id,
  region: "제주시",
  place: "",
  lat: 33.4,
  lng: 126.5,
  months,
  summary: "",
  highlights: [],
  tags: [],
});

describe("pinStatus", () => {
  it("이번 달 · 다음 달 · 그 뒤", () => {
    expect(pinStatus({ months: [11] }, 11)).toBe("now");
    expect(pinStatus({ months: [12, 1] }, 11)).toBe("soon");
    expect(pinStatus({ months: [1] }, 12)).toBe("soon"); // 해를 넘겨도 다음 달
    expect(pinStatus({ months: [4] }, 11)).toBe("later");
  });
});

describe("festivalPins", () => {
  const sample = [make("now", [11]), make("later", [4]), make("soon", [12])];

  it("이번 달 핀이 맨 위에 그려지도록 마지막에 온다", () => {
    expect(festivalPins(sample, 11).map((p) => p.status)).toEqual(["later", "soon", "now"]);
  });
  it("달을 모르면 모두 later", () => {
    expect(festivalPins(sample, null).every((p) => p.status === "later")).toBe(true);
  });
  it("열리는 달 글을 붙인다", () => {
    expect(festivalPins([make("x", [3, 4])], 1)[0].months).toBe("3 ~ 4월");
  });
  it("시기별 개수", () => {
    expect(countByStatus(festivalPins(sample, 11))).toEqual({ now: 1, soon: 1, later: 1 });
  });
});

describe("축제 위치 자료", () => {
  it("모든 축제가 제주도 지도 범위 안에 있다", () => {
    const [[south, west], [north, east]] = JEJU_BOUNDS;
    for (const f of FESTIVALS) {
      expect(f.lat, f.name).toBeGreaterThan(south);
      expect(f.lat, f.name).toBeLessThan(north);
      expect(f.lng, f.name).toBeGreaterThan(west);
      expect(f.lng, f.name).toBeLessThan(east);
    }
  });
});
