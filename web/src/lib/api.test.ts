import { describe, expect, it, vi } from "vitest";
import { getLocalPlace, getLocalPlaces, NotFoundError, toFestival, type ApiFestival } from "./api";

const base: ApiFestival = {
  id: "canola",
  kind: "festival",
  icon: "flower",
  name: "서귀포 유채꽃축제",
  region: "서귀포시",
  place: "가시리",
  lat: 33.38,
  lng: 126.73,
  months: [4],
  dates: null,
  last_held: { start: "2026-04-04", end: "2026-04-05" },
  homepage: "https://www.sgpcanola.com/",
  summary: "소개",
  highlights: ["유채 RUN"],
  tags: ["꽃"],
  source: "공공데이터",
  image: { src: "https://upload.wikimedia.org/x.jpg", alt: "유채꽃", license: "CC0", page: null },
};

describe("toFestival (서버 모양 → 화면 모양)", () => {
  it("축제: last_held → lastHeld, null 칸은 빼기", () => {
    const f = toFestival(base);
    expect(f.lastHeld).toEqual({ start: "2026-04-04", end: "2026-04-05" });
    expect("dates" in f).toBe(false);
    expect(f.homepage).toBe("https://www.sgpcanola.com/");
    expect(f.image).toEqual({ src: "https://upload.wikimedia.org/x.jpg", alt: "유채꽃", license: "CC0" });
  });

  it("팝업: dates 를 그대로, 사진 · 홈페이지가 없으면 칸 없음", () => {
    const f = toFestival({
      ...base,
      kind: "popup",
      dates: { start: "2026-12-20", end: "2027-01-10" },
      last_held: null,
      homepage: null,
      image: null,
      tags: ["팝업"],
    });
    expect(f.kind).toBe("popup");
    expect(f.dates).toEqual({ start: "2026-12-20", end: "2027-01-10" });
    expect("lastHeld" in f).toBe(false);
    expect("homepage" in f).toBe(false);
    expect("image" in f).toBe(false);
  });
});

describe("특별한 제주 (GET /local · /local/{id})", () => {
  it("section 을 주면 ?section= 으로, 없으면 전체를 부름", async () => {
    const calls: string[] = [];
    vi.stubGlobal("fetch", async (url: string) => {
      calls.push(url);
      return new Response(JSON.stringify({ items: [], total: 0 }));
    });
    await getLocalPlaces("market");
    await getLocalPlaces();
    expect(calls[0]).toMatch(/\/local\?section=market$/);
    expect(calls[1]).toMatch(/\/local$/);
    vi.unstubAllGlobals();
  });
  it("없는 곳은 NotFoundError, 서버 오류는 Error", async () => {
    vi.stubGlobal("fetch", async () => new Response("{}", { status: 404 }));
    await expect(getLocalPlace("nope")).rejects.toBeInstanceOf(NotFoundError);
    vi.stubGlobal("fetch", async () => new Response("{}", { status: 500 }));
    await expect(getLocalPlaces()).rejects.toThrow("서버 응답 500");
    vi.unstubAllGlobals();
  });
});
