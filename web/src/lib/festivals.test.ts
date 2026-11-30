import { describe, expect, it } from "vitest";
import {
  FESTIVALS,
  cardBadge,
  filterFestivals,
  isEnded,
  isHeldIn,
  isOpenToday,
  jejuMonth,
  jejuToday,
  monthsBetween,
  monthsLabel,
  monthsUntil,
  periodLabel,
  type Festival,
  type FestivalFilter,
} from "./festivals";

const make = (id: string, months: number[], extra: Partial<Festival> = {}): Festival => ({
  id,
  icon: "fish",
  name: `${id} 축제`,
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
const sample = [
  make("spring", [4], { tags: ["꽃"] }),
  make("winter", [12, 1], { region: "서귀포시", tags: ["해돋이"] }),
  make("autumn", [10], { highlights: ["방어회"], tags: ["먹거리"] }),
];
const all: FestivalFilter = { tag: null, region: "전체", keyword: "", month: null };

// 팝업 예시: 11월 20일 ~ 1월 4일
const popupSample = make("pop", [11, 12, 1], {
  dates: { start: "2026-11-20", end: "2027-01-04" },
  tags: ["팝업"],
});
const endedPopup = make("ended", [10], { dates: { start: "2026-10-01", end: "2026-10-31" }, tags: ["팝업"] });

describe("jejuMonth · jejuToday", () => {
  it("UTC 로는 11월 말이어도 한국 시간이 12월이면 12", () => {
    expect(jejuMonth(new Date("2026-11-30T20:00:00Z"))).toBe(12);
  });
  it("오늘 날짜를 한국 시간 '연-월-일' 글로", () => {
    expect(jejuToday(new Date("2026-11-30T20:00:00Z"))).toBe("2026-12-01");
  });
});

describe("isHeldIn · monthsUntil", () => {
  it("해를 넘기는 축제는 12월과 1월 모두 열림", () => {
    expect(isHeldIn({ months: [12, 1] }, 1)).toBe(true);
    expect(isHeldIn({ months: [12, 1] }, 2)).toBe(false);
  });
  it("이번 달이면 0, 지난 달이면 다음 해까지 남은 달", () => {
    expect(monthsUntil({ months: [4] }, 4)).toBe(0);
    expect(monthsUntil({ months: [4] }, 5)).toBe(11);
    expect(monthsUntil({ months: [12, 1] }, 11)).toBe(1);
  });
});

describe("monthsLabel · periodLabel", () => {
  it("한 달 · 여러 달", () => {
    expect(monthsLabel({ months: [10] })).toBe("10월");
    expect(monthsLabel({ months: [12, 1] })).toBe("12 ~ 1월");
  });
  it("팝업은 날짜로, 축제는 달로", () => {
    expect(periodLabel(popupSample)).toBe("11.20 ~ 1.4");
    expect(periodLabel({ months: [3, 4] })).toBe("3 ~ 4월");
  });
});

describe("팝업 기간", () => {
  it("기간에 걸친 달을 해를 넘겨서도 센다", () => {
    expect(monthsBetween("2026-11-20", "2027-01-04")).toEqual([11, 12, 1]);
    expect(monthsBetween("2026-12-05", "2026-12-25")).toEqual([12]);
  });
  it("열림 · 끝남 (첫날과 마지막 날 포함)", () => {
    expect(isOpenToday(popupSample, "2026-11-20")).toBe(true);
    expect(isOpenToday(popupSample, "2027-01-04")).toBe(true);
    expect(isOpenToday(popupSample, "2026-11-19")).toBe(false);
    expect(isEnded(popupSample, "2027-01-05")).toBe(true);
    expect(isEnded(make("x", [4]), "2099-12-31")).toBe(false); // 축제는 끝나지 않음
  });
  it("예시 팝업 자료의 달이 기간과 맞는다", () => {
    for (const f of FESTIVALS.filter((x) => x.dates)) {
      expect(f.months, f.name).toEqual(monthsBetween(f.dates!.start, f.dates!.end));
      expect(f.tags, f.name).toContain("팝업");
    }
  });
});

describe("cardBadge", () => {
  it("팝업: 열려 있음 · 곧 시작 · 기간 한정", () => {
    expect(cardBadge(popupSample, "2026-11-30")).toBe("지금 열려 있어요");
    expect(cardBadge(popupSample, "2026-10-15")).toBe("11.20 시작");
    expect(cardBadge(popupSample, "2026-06-01")).toBe("기간 한정");
  });
  it("축제: 이번 달 · 다음 달 · 그 밖엔 없음", () => {
    expect(cardBadge({ months: [11] }, "2026-11-30")).toBe("이번 달 열려요");
    expect(cardBadge({ months: [12, 1] }, "2026-11-30")).toBe("다음 달 열려요");
    expect(cardBadge({ months: [4] }, "2026-11-30")).toBeNull();
  });
  it("날짜를 모르면 팝업만 '기간 한정'", () => {
    expect(cardBadge(popupSample, null)).toBe("기간 한정");
    expect(cardBadge({ months: [4] }, null)).toBeNull();
  });
});

describe("filterFestivals", () => {
  it("이번 달에 가까운 순으로 줄 세운다", () => {
    expect(filterFestivals(sample, all, "2026-11-15").map((f) => f.id)).toEqual(["winter", "spring", "autumn"]);
  });
  it("달로 고르면 그 달 축제만", () => {
    expect(filterFestivals(sample, { ...all, month: 1 }, "2026-11-15").map((f) => f.id)).toEqual(["winter"]);
  });
  it("분류 · 지역 · 즐길 거리 검색", () => {
    expect(filterFestivals(sample, { ...all, tag: "꽃" }, "2026-01-01").map((f) => f.id)).toEqual(["spring"]);
    expect(filterFestivals(sample, { ...all, region: "서귀포시" }, "2026-01-01").map((f) => f.id)).toEqual(["winter"]);
    expect(filterFestivals(sample, { ...all, keyword: "방어" }, "2026-01-01").map((f) => f.id)).toEqual(["autumn"]);
  });
  it("끝난 팝업은 빼고, 열린 팝업은 앞에", () => {
    const result = filterFestivals([...sample, popupSample, endedPopup], all, "2026-11-30").map((f) => f.id);
    expect(result).not.toContain("ended");
    expect(result[0]).toBe("pop");
  });
  it("같은 달에 시작하는 팝업은 먼저 시작하는 것부터", () => {
    const late = make("late", [12], { dates: { start: "2026-12-05", end: "2026-12-25" } });
    const early = make("early", [12], { dates: { start: "2026-12-01", end: "2026-12-31" } });
    expect(filterFestivals([late, early], all, "2026-11-30").map((f) => f.id)).toEqual(["early", "late"]);
  });
  it("날짜를 모르면(서버에서 그리는 중) 끝난 팝업도 가리지 않는다", () => {
    expect(filterFestivals([endedPopup], all, null).map((f) => f.id)).toEqual(["ended"]);
  });
  it("맞는 곳이 없으면 빈 목록", () => {
    expect(filterFestivals(sample, { ...all, month: 7 }, "2026-01-01")).toEqual([]);
  });
});
