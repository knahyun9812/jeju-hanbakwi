import { describe, expect, it } from "vitest";
import { type Festival } from "./festivals";
import { countByStatus, detailHref, festivalPins, JEJU_BOUNDS, JEJU_MAX_BOUNDS, mainGenre, osmHref, pinStatus, venueName } from "./festivalMap";

const make = (id: string, months: number[], extra: Partial<Festival> = {}): Festival => ({
  id,
  kind: extra.dates ? "popup" : "festival",
  genre: extra.dates ? "popup" : "festival",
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
    expect(pin.shape).toBe("square");
    expect(pin.label).toBe("기간 한정 팝업");
    expect(pin.links.map((l) => l.href)).toEqual(["/festivals/p", "/culture?genre=popup"]); // 상세 먼저
    expect(pin.status).toBe("soon");
    expect(pin.genre).toBe("popup"); // 핀 색 = 분야 색
  });
  it("끝난 팝업은 지도에서 뺀다", () => {
    const ended = make("e", [10], { dates: { start: "2026-10-01", end: "2026-10-31" } });
    expect(festivalPins([ended, ...sample], "2026-11-30").map((p) => p.id)).not.toContain("e");
  });
  it("같은 공연장의 전시 · 공연은 핀 하나로 묶는다", () => {
    const at = { lat: 33.5, lng: 126.53, place: "제주문예회관 대극장" };
    const show = make("e1", [12], { ...at, place: "제주문예회관 제1전시실", kind: "exhibition", genre: "art", icon: "palette", dates: { start: "2026-12-05", end: "2026-12-10" } });
    const concert1 = make("p1", [12], { ...at, kind: "performance", genre: "music", icon: "theater", dates: { start: "2026-12-08", end: "2026-12-08" } });
    const concert2 = make("p2", [1], { ...at, kind: "performance", genre: "music", icon: "theater", dates: { start: "2027-01-09", end: "2027-01-09" } });
    const pins = festivalPins([show, concert1, concert2, ...sample], "2026-12-01");
    const venue = pins.find((p) => p.id.startsWith("venue-"))!;
    expect(pins).toHaveLength(4); // 축제 3 + 공연장 1
    expect(venue.name).toBe("제주문예회관");
    expect(venue.period).toBe("전시 1 · 공연 2");
    expect(venue.icon).toBe("theater");
    expect(venue.status).toBe("now"); // 이번 달에 열리는 것이 하나라도 있으면
    expect(venue.genre).toBe("music"); // 전시 1 · 공연 2 → 많은 쪽 색
    expect(venue.links.map((l) => l.href)).toEqual(["/culture?genre=art", "/culture?genre=music"]);
  });
  it("공연장 핀 색: 가장 많은 분야, 같으면 먼저 나온 분야", () => {
    expect(mainGenre(["art", "music", "music"])).toBe("music");
    expect(mainGenre(["heritage", "art"])).toBe("heritage");
  });
  it("시기별 개수", () => {
    expect(countByStatus(festivalPins(sample, "2026-11-30"))).toEqual({ now: 1, soon: 1, later: 1, always: 0 });
  });
});

describe("주소", () => {
  it("상세 · 지도 주소", () => {
    expect(detailHref("jac-19362")).toBe("/festivals/jac-19362");
    expect(osmHref(33.5, 126.53)).toBe("https://www.openstreetmap.org/?mlat=33.5&mlon=126.53#map=17/33.5/126.53");
  });
});

describe("venueName", () => {
  it("장소들의 같은 앞부분 낱말까지", () => {
    expect(venueName(["제주문예회관 대극장", "제주문예회관 제1전시실 · 제2전시실"])).toBe("제주문예회관");
    expect(venueName(["문화공간 양", "문화공간 양"])).toBe("문화공간 양"); // 첫 낱말만 자르면 "문화공간"이 됨
    expect(venueName(["헌마공신 김만일기념관"])).toBe("헌마공신 김만일기념관");
    expect(venueName(["가 나", "다 라"])).toBe("가 나"); // 같은 낱말이 없으면 첫 장소
  });
});

describe("지도 범위 (제주도만)", () => {
  const [[south, west], [north, east]] = JEJU_MAX_BOUNDS;
  it("바깥 테두리가 제주도 전체 범위를 감싼다", () => {
    expect(south).toBeLessThan(JEJU_BOUNDS[0][0]);
    expect(west).toBeLessThan(JEJU_BOUNDS[0][1]);
    expect(north).toBeGreaterThan(JEJU_BOUNDS[1][0]);
    expect(east).toBeGreaterThan(JEJU_BOUNDS[1][1]);
  });
  it("마라도 · 우도는 들어오고, 육지(완도 · 추자도 북쪽)는 들어오지 않는다", () => {
    const inside = (lat: number, lng: number) => lat >= south && lat <= north && lng >= west && lng <= east;
    expect(inside(33.117, 126.267)).toBe(true); // 마라도
    expect(inside(33.506, 126.953)).toBe(true); // 우도
    expect(inside(34.311, 126.755)).toBe(false); // 완도
    expect(inside(33.95, 126.3)).toBe(false); // 추자도
  });
});

describe("문화공간도 지도에 올린다", () => {
  it("늘 열린 곳 색(always) · 「문화공간」 표시 · 상시 운영, 행사 핀보다 아래에 그린다", () => {
    const book = make("book", [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12], { kind: "space", genre: "space" });
    const show = make("show", [12], { kind: "exhibition", dates: { start: "2026-12-01", end: "2026-12-20" } });
    const pins = festivalPins([show, book], "2026-12-02");
    expect(pins.map((p) => p.id)[0]).toBe("book"); // 맨 아래(먼저 그림)
    const pin = pins[0];
    expect([pin.status, pin.label, pin.period]).toEqual(["always", "문화공간", "상시 운영"]);
    expect(countByStatus(pins)).toEqual({ now: 1, soon: 0, later: 0, always: 1 });
  });
});
