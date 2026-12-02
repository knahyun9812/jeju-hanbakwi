import { describe, expect, it } from "vitest";
import {
  cardBadge,
  FESTIVAL_CATEGORIES,
  filterFestivals,
  isEnded,
  isHeldIn,
  isOpenToday,
  isPoster,
  isShownNow,
  jejuMonth,
  jejuToday,
  genreLabel,
  kindLabel,
  monthsLabel,
  monthsUntil,
  parseGenre,
  periodLabel,
  photoSource,
  type Festival,
  type FestivalFilter,
} from "./festivals";

const make = (id: string, months: number[], extra: Partial<Festival> = {}): Festival => ({
  id,
  kind: extra.dates ? "popup" : "festival",
  genre: extra.dates ? "popup" : "festival",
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
  make("winter", [12, 1], { region: "서귀포시", tags: ["공연"] }),
  make("autumn", [10], { highlights: ["방어회"], tags: ["먹거리"] }),
];
const all: FestivalFilter = { genre: null, tag: null, region: "전체", keyword: "", month: null };

// 팝업 예시: 11월 20일 ~ 1월 4일
const popupSample = make("pop", [11, 12, 1], {
  dates: { start: "2026-11-20", end: "2027-01-04" },
  tags: ["팝업"],
});
const endedPopup = make("ended", [10], { dates: { start: "2026-10-01", end: "2026-10-31" }, tags: ["팝업"] });

describe("분야 이름 · 주소의 ?genre", () => {
  it("kindLabel(카드 표시) · genreLabel · parseGenre", () => {
    expect(kindLabel("exhibition")).toBe("전시");
    expect(genreLabel("heritage")).toBe("전통·역사");
    expect(parseGenre("film")).toBe("film");
    expect(parseGenre("exhibition")).toBeNull(); // 옛 kind 값은 genre 가 아님
    expect(parseGenre(null)).toBeNull();
  });
  it("분류: 전체 → 분야 아홉 칸(목차 순서) → 축제 성격", () => {
    expect(FESTIVAL_CATEGORIES.slice(1, 10).map((c) => c.label)).toEqual([
      "전시·예술", "공연·음악", "영화·영상", "축제·행사", "체험·취미", "문화공간", "자연·야외", "전통·역사", "팝업",
    ]);
    expect(FESTIVAL_CATEGORIES.slice(10).map((c) => c.tag)).toEqual(["꽃", "바다", "먹거리", "특산품"]);
  });
});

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
    expect(periodLabel({ months: [12], dates: { start: "2026-12-05", end: "2026-12-05" } })).toBe("12.5"); // 하루 공연
  });
});

describe("팝업 기간", () => {
  it("열림 · 끝남 (첫날과 마지막 날 포함)", () => {
    expect(isOpenToday(popupSample, "2026-11-20")).toBe(true);
    expect(isOpenToday(popupSample, "2027-01-04")).toBe(true);
    expect(isOpenToday(popupSample, "2026-11-19")).toBe(false);
    expect(isEnded(popupSample, "2027-01-05")).toBe(true);
    expect(isEnded(make("x", [4]), "2099-12-31")).toBe(false); // 축제는 끝나지 않음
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
  it("분야(genre)로 거른다 — 날짜가 정해진 전시도 「전통·역사」면 그 칸에", () => {
    const show = make("show", [12], { kind: "exhibition", genre: "art", dates: { start: "2026-12-05", end: "2026-12-10" } });
    const history = make("history", [12], { kind: "exhibition", genre: "heritage", dates: { start: "2026-12-05", end: "2026-12-10" } });
    const list = [...sample, show, history, popupSample];
    expect(filterFestivals(list, { ...all, genre: "art" }, "2026-11-30").map((f) => f.id)).toEqual(["show"]);
    expect(filterFestivals(list, { ...all, genre: "heritage" }, "2026-11-30").map((f) => f.id)).toEqual(["history"]);
    expect(filterFestivals(list, { ...all, genre: "festival" }, "2026-11-30")).toHaveLength(3);
  });
  it("언제(오늘 · 이번 주말 · 날짜) · 실내만", () => {
    const concert = make("concert", [12], { kind: "performance", indoor: true, dates: { start: "2026-12-05", end: "2026-12-05" } });
    const busking = make("busking", [12], { kind: "performance", indoor: false, dates: { start: "2026-12-01", end: "2026-12-09" } });
    const list = [concert, busking, ...sample];
    expect(filterFestivals(list, { ...all, when: "weekend" }, "2026-12-01").map((f) => f.id)).toEqual(["busking", "concert"]); // 먼저 시작한 것부터
    expect(filterFestivals(list, { ...all, when: "today" }, "2026-12-01").map((f) => f.id)).toEqual(["busking"]);
    expect(filterFestivals(list, { ...all, when: "2026-12-05", indoorOnly: true }, "2026-12-01").map((f) => f.id)).toEqual(["concert"]);
    expect(filterFestivals(list, { ...all, indoorOnly: true }, "2026-12-01").map((f) => f.id)).toEqual(["concert"]); // 모름 · 야외는 뺌
  });
  it("스포츠는 2달 안에 열리는 것만 (먼 일정은 숨김)", () => {
    const swim = make("swim", [1], { kind: "sport", lastHeld: { start: "2026-01-01", end: "2026-01-01" } });
    const walk = make("walk", [3], { kind: "sport", lastHeld: { start: "2026-03-28", end: "2026-03-29" } });
    expect(filterFestivals([swim, walk], all, "2026-12-02").map((f) => f.id)).toEqual(["swim"]); // 1월은 1달 뒤, 3월은 3달 뒤
    expect(filterFestivals([swim, walk], all, "2027-02-01").map((f) => f.id)).toEqual(["walk"]); // 2월이 되면 걷기대회가 보임
    expect(isShownNow(walk, null)).toBe(true); // 오늘을 모르면 숨기지 않음
  });
  it("맞는 곳이 없으면 빈 목록", () => {
    expect(filterFestivals(sample, { ...all, month: 7 }, "2026-01-01")).toEqual([]);
  });
});

describe("포스터 · 사진 출처", () => {
  const img = { src: "https://x/a_t.jpg", alt: "", license: "공공데이터", page: "https://www.jeju.go.kr/jejuculture/index.htm" };
  it("전시 · 공연의 그림만 포스터(자르지 않음)", () => {
    expect(isPoster({ kind: "performance", image: img })).toBe(true);
    expect(isPoster({ kind: "festival", image: img })).toBe(false);
    expect(isPoster({ kind: "exhibition", image: undefined })).toBe(false);
    // 포스터가 없어 붙인 Wikimedia 분위기 사진은 포스터가 아님(사진처럼 꽉 채움)
    expect(isPoster({ kind: "exhibition", image: { ...img, license: "CC0", page: "https://commons.wikimedia.org/wiki/File:x.jpg" } })).toBe(false);
  });
  it("출처 이름", () => {
    expect(photoSource(img)).toBe("제주특별자치도");
    expect(photoSource({ page: "https://commons.wikimedia.org/wiki/File:x.jpg" })).toBe("Wikimedia Commons");
  });
});

describe("문화공간(늘 열린 곳)", () => {
  const book = make("book", [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12], { kind: "space", genre: "space" });
  it("기간 글 · 카드 표시는 상시 운영", () => {
    expect(periodLabel(book)).toBe("상시 운영");
    expect(cardBadge(book, "2026-12-02")).toBe("언제든 열려 있어요");
    expect(isEnded(book, "2027-12-31")).toBe(false);
  });
  it("전체 목록에서는 행사 뒤에, 오늘 · 실내만 조건에서도 늘 열린 곳으로", () => {
    const list = [book, ...sample];
    expect(filterFestivals(list, all, "2026-12-02").at(-1)?.id).toBe("book");
    expect(filterFestivals(list, { ...all, when: "today" }, "2026-12-02").map((f) => f.id)).toContain("book");
    expect(filterFestivals(list, { ...all, genre: "space" }, "2026-12-02").map((f) => f.id)).toEqual(["book"]);
  });
});
