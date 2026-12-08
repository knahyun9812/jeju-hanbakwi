import { describe, expect, it, vi } from "vitest";
import { askHelp, createReview, fetchFestivalPage, festivalQueryKey, fetchHelpUsage, fetchLocalPage, fetchReviews, getLocalPlace, getLocalPlaces, NotFoundError, reportReview, ReviewError, toFestival, UnauthorizedError, type ApiFestival } from "./api";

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

describe("문화생활 나눠 받기 (GET /festivals)", () => {
  it("조건은 매 묶음에 붙이고, cursor 는 받은 값을 그대로. 받은 모양을 화면 모양으로 바꿈", async () => {
    const calls: string[] = [];
    vi.stubGlobal("fetch", async (url: string) => {
      calls.push(url);
      return new Response(JSON.stringify({ items: [], next_cursor: 40, total: 57, counts: { now: 12, soon: 40, past: 5 } }));
    });
    const page = await fetchFestivalPage({ genre: "art", region: null, q: "" }, null);
    await fetchFestivalPage({ genre: "art", region: null, q: "" }, page.next_cursor);
    expect(calls[0]).toMatch(/\/festivals\?genre=art&size=20$/);
    expect(calls[1]).toMatch(/\/festivals\?genre=art&cursor=40&size=20$/);
    expect(page).toEqual({ items: [], next_cursor: 40, total: 57, counts: { now: 12, soon: 40, past: 5 } }); // 칩 개수도 그대로
    vi.unstubAllGlobals();
  });
});

describe("특별한 제주 (GET /local · /local/{id})", () => {
  it("전체는 /local/all, 나눠 받기는 처음엔 cursor 없이 · 다음엔 받은 cursor 와 같은 조건으로", async () => {
    const calls: string[] = [];
    vi.stubGlobal("fetch", async (url: string) => {
      calls.push(url);
      return new Response(JSON.stringify({ items: [], next_cursor: null, total: 0 }));
    });
    await getLocalPlaces();
    await fetchLocalPage({ section: "oreum", filter: "보통" }, null);
    await fetchLocalPage({ section: "oreum", filter: "보통" }, 20);
    expect(calls[0]).toMatch(/\/local\/all$/);
    expect(calls[1]).toMatch(/\/local\?section=oreum&filter=%EB%B3%B4%ED%86%B5&size=20$/);
    expect(calls[2]).toMatch(/\/local\?section=oreum&filter=%EB%B3%B4%ED%86%B5&cursor=20&size=20$/);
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

describe("도움말 AI (POST /help/ask · GET /help/usage)", () => {
  it("토큰은 Authorization, 본인 키는 X-Gemini-Key 로만 보냄", async () => {
    let seen: RequestInit | undefined;
    vi.stubGlobal("fetch", async (_url: string, init?: RequestInit) => {
      seen = init;
      return Response.json({ answer: "a", status: "ok", free_left: 2 });
    });
    const result = await askHelp("후기는요?", "tok", "AIza1");
    const headers = seen?.headers as Record<string, string>;
    expect(result.status).toBe("ok");
    expect(headers.Authorization).toBe("Bearer tok");
    expect(headers["X-Gemini-Key"]).toBe("AIza1");
    expect(JSON.parse(String(seen?.body))).toEqual({ question: "후기는요?" });
    vi.unstubAllGlobals();
  });
  it("키가 없으면 X-Gemini-Key 를 붙이지 않음", async () => {
    let headers: Record<string, string> = {};
    vi.stubGlobal("fetch", async (_url: string, init?: RequestInit) => {
      headers = init?.headers as Record<string, string>;
      return Response.json({ free_limit: 3, free_left: 3 });
    });
    expect((await fetchHelpUsage("tok")).free_left).toBe(3);
    expect("X-Gemini-Key" in headers).toBe(false);
    vi.unstubAllGlobals();
  });
  it("401 은 UnauthorizedError, 500 은 Error", async () => {
    vi.stubGlobal("fetch", async () => new Response("{}", { status: 401 }));
    await expect(askHelp("q", "old")).rejects.toBeInstanceOf(UnauthorizedError);
    await expect(fetchHelpUsage("old")).rejects.toBeInstanceOf(UnauthorizedError);
    vi.stubGlobal("fetch", async () => new Response("{}", { status: 500 }));
    await expect(askHelp("q", "tok")).rejects.not.toBeInstanceOf(UnauthorizedError);
    vi.unstubAllGlobals();
  });
});

describe("후기 (GET /reviews · POST /reviews · 신고)", () => {
  it("목록: kind · place_id 를 쿼리로, 토큰이 있을 때만 Authorization", async () => {
    let seenUrl = "";
    let headers: Record<string, string> = {};
    vi.stubGlobal("fetch", async (url: string, init?: RequestInit) => {
      seenUrl = url;
      headers = init?.headers as Record<string, string>;
      return Response.json({ items: [], total: 0, emotions: {}, tags: {} });
    });
    await fetchReviews("local", "오일장 1", null);
    expect(seenUrl).toContain("/reviews?kind=local&place_id=%EC%98%A4");
    expect("Authorization" in headers).toBe(false);
    await fetchReviews("festival", "canola", "tok");
    expect(headers.Authorization).toBe("Bearer tok");
    vi.unstubAllGlobals();
  });
  it("쓰기: 본문에 kind · place_id 를 붙여 보냄", async () => {
    let body: unknown = null;
    vi.stubGlobal("fetch", async (_url: string, init?: RequestInit) => {
      body = JSON.parse(String(init?.body));
      return Response.json({ id: 1 }, { status: 201 });
    });
    await createReview("festival", "canola", { body: "좋았어요", emotion: "love", tags: ["지꺼지다"] }, "tok");
    expect(body).toEqual({ kind: "festival", place_id: "canola", body: "좋았어요", emotion: "love", tags: ["지꺼지다"] });
    vi.unstubAllGlobals();
  });
  it("401 은 UnauthorizedError, 400 · 409 는 status 와 detail 을 가진 ReviewError", async () => {
    vi.stubGlobal("fetch", async () => new Response("{}", { status: 401 }));
    await expect(reportReview(1, "old")).rejects.toBeInstanceOf(UnauthorizedError);
    vi.stubGlobal("fetch", async () => Response.json({ detail: "고운 말로 다시 써 주세요." }, { status: 400 }));
    const error = await createReview("festival", "x", { body: "b", emotion: null, tags: [] }, "tok").catch((e) => e);
    expect(error).toBeInstanceOf(ReviewError);
    expect(error.status).toBe(400);
    expect(error.detail).toBe("고운 말로 다시 써 주세요.");
    vi.stubGlobal("fetch", async () => new Response("", { status: 409 }));
    const dup = await createReview("festival", "x", { body: "b", emotion: null, tags: [] }, "tok").catch((e) => e);
    expect(dup.status).toBe(409);
    expect(dup.detail).toBeNull();
    vi.unstubAllGlobals();
  });
});

describe("festivalQueryKey · 상태 칩", () => {
  it("칩마다 다른 key 라 칩을 바꾸면 처음부터 다시 받는다", () => {
    expect(festivalQueryKey({ genre: "art", status: "now" })).toBe("?genre=art&status=now");
    expect(festivalQueryKey({ genre: "art", status: "past" })).not.toBe(festivalQueryKey({ genre: "art", status: "now" }));
  });
  it("문화공간(status 없음)은 주소에 status 를 붙이지 않는다", () => {
    expect(festivalQueryKey({ genre: "space", status: null })).toBe("?genre=space");
  });
});
