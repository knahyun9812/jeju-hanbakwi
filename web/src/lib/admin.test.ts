import { afterEach, describe, expect, it, vi } from "vitest";
import { adminErrorText, appendPage, changedFields, checkPlaceForm, emptyForm, formFromRow, formToBody, replaceItem, splitList, type PlaceForm } from "./admin";
import { AdminError, adminList, adminPatch, adminQueryString, UnauthorizedError, type AdminFestival } from "./api";
import { ADMIN_TEXT } from "./brand";

const e = ADMIN_TEXT.errors;
const good: PlaceForm = { ...emptyForm("festivals"), name: "새 축제", lat: "33.5", lng: "126.5", startDate: "2026-05-01", endDate: "2026-05-03" };

const row: AdminFestival = {
  id: "canola", kind: "festival", icon: "flower", name: "유채꽃축제", region: "서귀포시", place: "가시리",
  lat: 33.38, lng: 126.73, start_date: "2026-04-04", end_date: "2026-04-05", homepage: null, summary: "소개",
  highlights: ["유채 RUN"], tags: ["꽃"], indoor: false, source: "공공데이터", hidden: false,
};

describe("checkPlaceForm (서버와 같은 검사 · 같은 문구)", () => {
  it("맞는 값이면 null", () => {
    expect(checkPlaceForm("festivals", good)).toBeNull();
    expect(checkPlaceForm("local", { ...emptyForm("local"), name: "새 오름", lat: "33.3", lng: "126.6" })).toBeNull();
  });

  it.each([
    [{ name: "   " }, e.name],
    [{ lat: "37.56", lng: "126.97" }, e.coords], // 서울
    [{ lat: "" }, e.coords],
    [{ lng: "abc" }, e.coords],
    [{ region: "서울" }, e.region],
    [{ type: "concert" }, e.kind],
    [{ icon: " " }, e.icon],
    [{ homepage: "www.example.com" }, e.homepage],
    [{ startDate: "" }, e.dates],
    [{ endDate: "2026-04-30" }, e.dateOrder],
  ])("잘못된 값 %o → 안내 문구", (change, message) => {
    expect(checkPlaceForm("festivals", { ...good, ...change })).toBe(message);
  });

  it("문화공간은 기간 없이 됨, 특별한 제주는 칸 검사", () => {
    expect(checkPlaceForm("festivals", { ...good, type: "space", startDate: "", endDate: "" })).toBeNull();
    expect(checkPlaceForm("local", { ...good, type: "cafe" })).toBe(e.section);
  });
});

describe("formToBody · changedFields", () => {
  it("글자 칸 → 서버 칸(숫자 · 목록 · null)", () => {
    const body = formToBody("festivals", { ...good, tags: " 꽃, , 바다 ", homepage: " ", indoor: "true" });
    expect(body).toMatchObject({ kind: "festival", name: "새 축제", lat: 33.5, lng: 126.5, tags: ["꽃", "바다"], homepage: null, indoor: true, start_date: "2026-05-01" });
    expect(formToBody("local", { ...emptyForm("local"), where: "주소" })).toMatchObject({ section: "market", address: "주소" });
  });

  it("DB 줄 → 입력 칸 → 본문이 원래 값과 같고, 바뀐 칸만 고르기", () => {
    const before = formToBody("festivals", formFromRow(row));
    expect(before).toMatchObject({ name: "유채꽃축제", highlights: ["유채 RUN"], indoor: false, start_date: "2026-04-04" });
    expect(changedFields(before, before)).toEqual({});
    const after = formToBody("festivals", { ...formFromRow(row), summary: "새 소개", tags: "꽃, 봄" });
    expect(changedFields(before, after)).toEqual({ summary: "새 소개", tags: ["꽃", "봄"] });
  });

  it("splitList", () => {
    expect(splitList("a, b ,,c")).toEqual(["a", "b", "c"]);
    expect(splitList("")).toEqual([]);
  });
});

describe("목록 합치기", () => {
  it("더 보기는 겹친 것을 한 번만", () => {
    expect(appendPage([{ id: 1 }, { id: 2 }], [{ id: 2 }, { id: 3 }]).map((x) => x.id)).toEqual([1, 2, 3]);
  });
  it("고친 줄 바꿔 끼우기", () => {
    expect(replaceItem([{ id: "a", v: 1 }, { id: "b", v: 1 }], { id: "b", v: 2 })).toEqual([{ id: "a", v: 1 }, { id: "b", v: 2 }]);
  });
});

describe("adminErrorText", () => {
  it("서버 안내 문구를 그대로, 401 은 다시 로그인, 꺼짐은 서버 문구", () => {
    expect(adminErrorText(new AdminError(422, "이름을 적어 주세요."))).toBe("이름을 적어 주세요.");
    expect(adminErrorText(new AdminError(403, null))).toBe(ADMIN_TEXT.forbidden);
    expect(adminErrorText(new AdminError(401, "x"))).toBe(ADMIN_TEXT.sessionExpired);
    expect(adminErrorText(new UnauthorizedError("401"))).toBe(ADMIN_TEXT.sessionExpired);
    expect(adminErrorText(new TypeError("Failed to fetch"))).toBe(ADMIN_TEXT.serverDown);
  });
});

describe("관리자 주소 (lib/api.ts)", () => {
  afterEach(() => vi.unstubAllGlobals());

  it("쿼리: 빈 값은 빼고 보냄", () => {
    expect(adminQueryString({})).toBe("");
    expect(adminQueryString({ q: " 유채 ", hidden: "true", cursor: 20, size: 20 })).toBe("?q=%EC%9C%A0%EC%B1%84&hidden=true&cursor=20&size=20");
    expect(adminQueryString({ q: "  ", hidden: "", cursor: 0 })).toBe("");
  });

  it("목록: 토큰을 붙여 부름", async () => {
    const fetchMock = vi.fn().mockResolvedValue(new Response(JSON.stringify({ items: [], next_cursor: null, total: 0 })));
    vi.stubGlobal("fetch", fetchMock);
    await adminList("festivals", { hidden: "false" }, "tok");
    const [url, init] = fetchMock.mock.calls[0];
    expect(url).toMatch(/\/admin\/festivals\?hidden=false$/);
    expect(init.headers.Authorization).toBe("Bearer tok");
  });

  it("거절: 상태와 서버 문구를 AdminError 로", async () => {
    vi.stubGlobal("fetch", vi.fn().mockResolvedValue(new Response(JSON.stringify({ detail: "자기 자신은 정지할 수 없어요." }), { status: 400 })));
    const error = await adminPatch("users", "me", { suspended: true }, "tok").catch((x: unknown) => x);
    expect(error).toBeInstanceOf(AdminError);
    expect((error as AdminError).status).toBe(400);
    expect((error as AdminError).detail).toBe("자기 자신은 정지할 수 없어요.");
  });
});
