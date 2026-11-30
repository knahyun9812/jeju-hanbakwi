import { describe, expect, it } from "vitest";
import { FESTIVALS, type Festival } from "./festivals";
import { JEJU_BOUNDS, countByStatus, festivalPins, pinStatus } from "./festivalMap";

const make = (id: string, months: number[], extra: Partial<Festival> = {}): Festival => ({
  id,
  icon: "fish",
  name: id,
  region: "제주시",
  place: "",
  lat: 33.4,
  lng: 126.5,
  months,
  summary: "",
  highlights: [],
  tags: [],
  ...extra,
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
    expect(festivalPins(sample, "2026-11-30").map((p) => p.status)).toEqual(["later", "soon", "now"]);
  });
  it("날짜를 모르면 모두 later", () => {
    expect(festivalPins(sample, null).every((p) => p.status === "later")).toBe(true);
  });
  it("기간 글을 붙인다(축제는 달, 팝업은 날짜)", () => {
    expect(festivalPins([make("x", [3, 4])], "2026-01-01")[0].period).toBe("3 ~ 4월");
    const pop = make("p", [12], { dates: { start: "2026-12-05", end: "2026-12-25" } });
    const [pin] = festivalPins([pop], "2026-11-30");
    expect(pin.period).toBe("12.5 ~ 12.25");
    expect(pin.popup).toBe(true);
    expect(pin.status).toBe("soon");
  });
  it("끝난 팝업은 지도에서 뺀다", () => {
    const ended = make("e", [10], { dates: { start: "2026-10-01", end: "2026-10-31" } });
    expect(festivalPins([ended, ...sample], "2026-11-30").map((p) => p.id)).not.toContain("e");
  });
  it("시기별 개수", () => {
    expect(countByStatus(festivalPins(sample, "2026-11-30"))).toEqual({ now: 1, soon: 1, later: 1 });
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
