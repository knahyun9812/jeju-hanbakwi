// 임시 데이터(FESTIVALS)가 화면 규칙을 지키는지 확인합니다: 개수 · 좌표 · 사진 라이선스 · 출처 표시.
import { describe, expect, it } from "vitest";
import { FESTIVALS, SPECIALTIES, lastHeldLabel, monthsBetween, popup } from "./festivals";
import { FESTIVAL_IMAGES } from "./festivalImages";

const festivals = FESTIVALS.filter((f) => !f.dates);

describe("축제 · 팝업 임시 데이터", () => {
  it("공공데이터 축제 16곳만 있고, 지어낸 예시 팝업은 없다", () => {
    expect(festivals).toHaveLength(16);
    expect(FESTIVALS).toHaveLength(16);
    expect(FESTIVALS.some((f) => f.name.includes("예시"))).toBe(false);
    expect(new Set(FESTIVALS.map((f) => f.id)).size).toBe(FESTIVALS.length);
  });

  it("모든 좌표가 제주도 안에 있다", () => {
    for (const f of FESTIVALS) {
      expect(f.lat, f.name).toBeGreaterThan(33.1);
      expect(f.lat, f.name).toBeLessThan(33.6);
      expect(f.lng, f.name).toBeGreaterThan(126.1);
      expect(f.lng, f.name).toBeLessThan(127.0);
    }
  });

  it("축제는 공공데이터 개최 기록이 있고, 달이 그 기간과 맞는다", () => {
    for (const f of festivals) {
      expect(f.lastHeld, f.name).toBeDefined();
      expect(f.months, f.name).toEqual(monthsBetween(f.lastHeld!.start, f.lastHeld!.end));
    }
  });

  it("popup() 은 기간에서 달을 채우고 팝업 분류 · 가게 그림을 붙인다(나중에 실제 팝업을 넣을 때 씀)", () => {
    const p = popup({
      id: "p",
      name: "팝업",
      region: "제주시",
      place: "",
      lat: 33.5,
      lng: 126.5,
      dates: { start: "2026-12-20", end: "2027-01-10" },
      summary: "",
      highlights: [],
      tags: ["먹거리"],
    });
    expect(p.months).toEqual([12, 1]);
    expect(p.tags).toEqual(["팝업", "먹거리"]);
    expect(p.icon).toBe("store");
  });

  it("모든 카드에 사진이 있고, 사진은 CC0 · 퍼블릭 도메인뿐이다", () => {
    for (const f of FESTIVALS) {
      expect(f.image, f.name).toBeDefined();
      expect(["CC0", "퍼블릭 도메인"]).toContain(f.image!.license);
    }
    for (const image of Object.values(FESTIVAL_IMAGES)) {
      expect(image.src).toMatch(/^https:\/\/upload\.wikimedia\.org\/wikipedia\/commons\/thumb\//);
      expect(image.page).toMatch(/^https:\/\/commons\.wikimedia\.org\/wiki\/File:/);
    }
  });

  it("특산품은 모두 있는 축제를 가리킨다", () => {
    const ids = new Set(FESTIVALS.map((f) => f.id));
    for (const s of SPECIALTIES) expect(ids.has(s.festivalId), s.name).toBe(true);
  });
});

describe("lastHeldLabel", () => {
  it("기간 · 하루 · 기록 없음", () => {
    expect(lastHeldLabel({ lastHeld: { start: "2026-04-04", end: "2026-04-05" } })).toBe("2026년 4.4 ~ 4.5 열림");
    expect(lastHeldLabel({ lastHeld: { start: "2026-01-01", end: "2026-01-01" } })).toBe("2026년 1.1 열림");
    expect(lastHeldLabel({})).toBeNull();
  });
});
