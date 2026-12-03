import { describe, expect, it } from "vitest";
import type { LocalPlace } from "./api";
import { applyFilter, countBySection, isBeachSeason, isOpenToday, localPins, parseSection, placeLine, SECTION_FILTERS, sortMarkets } from "./localPlaces";

/** 시험용 한 곳. 필요한 칸만 바꿔 씁니다. */
function place(over: Partial<LocalPlace>): LocalPlace {
  return {
    id: "x",
    section: "market",
    icon: "store",
    name: "이름",
    region: "제주시",
    address: "주소",
    lat: 33.5,
    lng: 126.5,
    summary: "소개",
    tags: [],
    info: [],
    homepage: null,
    source: "공공데이터",
    market_days: null,
    next_market_day: null,
    course: null,
    oreum: null,
    beach: null,
    menus: null,
    ...over,
  };
}

const jungmun = place({ id: "m-jm", name: "중문오일시장", market_days: [3, 8], next_market_day: "2026-12-03" });
const jeju = place({ id: "m-jj", name: "제주시민속오일시장", market_days: [2, 7], next_market_day: "2026-12-07" });
const gosung = place({ id: "m-gs", name: "고성오일시장", market_days: [4, 9], next_market_day: "2026-12-04" });

describe("칸 고르기", () => {
  it("?section= 읽기, 모르면 오일장", () => {
    expect(parseSection("oreum")).toBe("oreum");
    expect(parseSection("zzz")).toBe("market");
    expect(parseSection(null)).toBe("market");
  });
  it("칸마다 개수", () => {
    const counts = countBySection([jungmun, jeju, place({ section: "oreum" })]);
    expect(counts.market).toBe(2);
    expect(counts.oreum).toBe(1);
    expect(counts.myth).toBe(0);
  });
});

describe("오일장", () => {
  it("오늘 서는 장 · 다음 장날 순 줄 세우기", () => {
    expect(isOpenToday(jungmun, "2026-12-03")).toBe(true);
    expect(isOpenToday(jeju, "2026-12-03")).toBe(false);
    expect(isOpenToday(jungmun, null)).toBe(false);
    expect(sortMarkets([jeju, gosung, jungmun], "2026-12-03").map((p) => p.id)).toEqual(["m-jm", "m-gs", "m-jj"]);
  });
  it("서버의 다음 장날이 낡아도 오늘로 다시 셈 (자정을 넘긴 화면)", () => {
    // 서버는 12-03 이라고 했지만 오늘이 12-04 면 다음 장은 12-08
    expect(placeLine(jungmun, "2026-12-04")).toBe("장날 3 · 8일 · 다음 장 12월 8일");
    expect(placeLine(jungmun, "2026-12-03")).toBe("장날 3 · 8일 · 오늘 열려요");
    expect(placeLine(jungmun, null)).toBe("장날 3 · 8일");
  });
  it("지도 핀: 칸 색, 오늘 서는 장은 크게 · 맨 위", () => {
    const pins = localPins([jungmun, jeju], "2026-12-03");
    expect(pins.map((p) => [p.id, p.big])).toEqual([
      ["m-jj", false],
      ["m-jm", true],
    ]);
    expect(pins[0].color).toBe("var(--local-market)");
    expect(pins[0].links).toEqual([{ label: "자세히 보기", href: "/special/m-jj" }]);
  });
  it("오일장이 아니면 한 줄은 소개", () => {
    expect(placeLine(place({ section: "oreum", summary: "작은 오름" }), "2026-12-03")).toBe("작은 오름");
  });
});

describe("칸 거르개", () => {
  const oreum = (id: string, effort: string) =>
    place({ id, section: "oreum", oreum: { relative_m: 1, altitude_m: 1, effort, parking: null, toilet: null } });
  const list = [oreum("a", "가볍게"), oreum("b", "보통"), oreum("c", "땀 좀 나요"), oreum("d", "보통")];

  it("오름: 걷기 부담으로", () => {
    expect(SECTION_FILTERS.oreum.map((f) => f.label)).toEqual(["가볍게", "보통", "땀 좀 나요"]);
    expect(applyFilter(list, "oreum", "보통").map((p) => p.id)).toEqual(["b", "d"]);
    expect(applyFilter(list, "oreum", "땀 좀 나요").map((p) => p.id)).toEqual(["c"]);
  });
  it("「전체」(null) · 그 칸에 없는 거르개는 그대로", () => {
    expect(applyFilter(list, "oreum", null)).toHaveLength(4);
    expect(applyFilter(list, "market", "보통")).toHaveLength(4);
  });
});

describe("해수욕장", () => {
  const beach = (id: string, crowd: string) =>
    place({ id, section: "beach", beach: { sand_m: 1, shower: true, parking: 1, visitors_last_year: 1, crowd } });
  it("한적한 곳만", () => {
    const list = [beach("a", "한적해요"), beach("b", "붐벼요"), beach("c", "보통")];
    expect(applyFilter(list, "beach", "quiet").map((p) => p.id)).toEqual(["a"]);
  });
  it("해수욕 철은 6~8월", () => {
    expect(isBeachSeason("2026-06-01")).toBe(true);
    expect(isBeachSeason("2026-08-31")).toBe(true);
    expect(isBeachSeason("2026-09-01")).toBe(false);
    expect(isBeachSeason("2026-12-03")).toBe(false);
    expect(isBeachSeason(null)).toBe(false);
  });
});

describe("올레길", () => {
  const course = (id: string, distance_km: number, island: boolean) =>
    place({ id, section: "olle", course: { number: id, distance_km, hours: "3시간", start: "가", end: "나", island } });
  const list = [course("1", 15.1, false), course("10-1", 4.3, true), course("9", 7.5, false), course("18-1", 18.2, true)];
  it("짧은 길(10km 이하) · 섬 코스", () => {
    expect(applyFilter(list, "olle", "short").map((p) => p.id)).toEqual(["10-1", "9"]);
    expect(applyFilter(list, "olle", "island").map((p) => p.id)).toEqual(["10-1", "18-1"]);
  });
  it("카드 한 줄: 거리 · 시간 · 시점 → 종점", () => {
    expect(placeLine(list[0], "2026-12-03")).toBe("15.1km · 3시간 · 가 → 나");
    const noEnd = place({ section: "olle", course: { number: "18-2", distance_km: 10.2, hours: "3시간", start: "신양항", end: "", island: true } });
    expect(placeLine(noEnd, "2026-12-03")).toBe("10.2km · 3시간 · 신양항");
  });
});

describe("향토음식", () => {
  const shop = (id: string, menus: string[]) => place({ id, section: "food", menus });
  const list = [
    shop("a", ["성게국", "보말국"]),
    shop("b", ["고기국수"]),
    shop("c", ["고등어(구이·조림)", "갈치조림"]),
    shop("d", ["자리물회", "돔베고기"]),
  ];
  it("메뉴 낱말 묶음으로 거르기 (국에 국수는 안 걸림)", () => {
    expect(SECTION_FILTERS.food.map((f) => f.label)).toEqual(["갈치", "고등어", "국", "물회", "고기"]);
    expect(applyFilter(list, "food", "국").map((p) => p.id)).toEqual(["a"]);
    expect(applyFilter(list, "food", "고기").map((p) => p.id)).toEqual(["b", "d"]);
    expect(applyFilter(list, "food", "고등어").map((p) => p.id)).toEqual(["c"]);
  });
});

describe("신화와 박물관", () => {
  const spot = (id: string, tags: string[]) => place({ id, section: "myth", tags });
  const list = [spot("samseong", ["신화"]), spot("haenyeo", ["해녀"]), spot("peace", ["4·3", "무료"]), spot("museum", ["역사", "무료"])];
  it("신화 · 해녀 · 4·3 · 무료 관람", () => {
    expect(applyFilter(list, "myth", "신화").map((p) => p.id)).toEqual(["samseong"]);
    expect(applyFilter(list, "myth", "해녀").map((p) => p.id)).toEqual(["haenyeo"]);
    expect(applyFilter(list, "myth", "4·3").map((p) => p.id)).toEqual(["peace"]);
    expect(applyFilter(list, "myth", "무료").map((p) => p.id)).toEqual(["peace", "museum"]);
  });
});
