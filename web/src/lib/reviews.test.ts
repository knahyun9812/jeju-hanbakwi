import { describe, expect, it } from "vitest";
import { ReviewError, UnauthorizedError, type Review } from "./api";
import { bodyProblem, emotionSummary, mineFirst, reviewDate, parseDraft, reviewFailure, submitBlock, tagSummary, toggleEmotion, toggleTag } from "./reviews";

const on = { configured: true, checking: false, token: "t", visited: true, editing: false };

describe("submitBlock (등록을 눌렀을 때 막는 까닭)", () => {
  it("로그인 설정이 없으면 off, 확인 중이면 checking", () => {
    expect(submitBlock({ ...on, configured: false })).toBe("off");
    expect(submitBlock({ ...on, checking: true })).toBe("checking");
  });
  it("로그인 안 했으면 login (다녀온 곳이어도)", () => {
    expect(submitBlock({ ...on, token: null })).toBe("login");
  });
  it("로그인했지만 다녀온 곳이 아니면 notVisited, 맞으면 바로 보냄(null)", () => {
    expect(submitBlock({ ...on, visited: false })).toBe("notVisited");
    expect(submitBlock(on)).toBeNull();
  });
  it("내 글 고치기는 다녀온 기록이 없어도 보냄", () => {
    expect(submitBlock({ ...on, visited: false, editing: true })).toBeNull();
  });
});

describe("parseDraft (로그인하러 다녀오는 동안 맡긴 글)", () => {
  it("맡긴 글을 되찾고, 깨졌으면 null", () => {
    expect(parseDraft(JSON.stringify({ body: "좋았어요", emotion: "love", tags: ["지꺼지다", 3] }))).toEqual({ body: "좋았어요", emotion: "love", tags: ["지꺼지다"] });
    expect(parseDraft(null)).toBeNull();
    expect(parseDraft("{깨짐")).toBeNull();
    expect(parseDraft(JSON.stringify({ emotion: "love" }))).toBeNull();
  });
});

describe("bodyProblem", () => {
  it("빈칸만이면 empty, 넘치면 long, 아니면 null", () => {
    expect(bodyProblem("   ", 300)).toBe("empty");
    expect(bodyProblem("가".repeat(301), 300)).toBe("long");
    expect(bodyProblem(` ${"가".repeat(300)} `, 300)).toBeNull();
  });
});

describe("toggleTag · toggleEmotion", () => {
  it("있으면 빼고 없으면 더하되 max 개까지만", () => {
    expect(toggleTag(["a"], "a", 5)).toEqual([]);
    expect(toggleTag(["a"], "b", 5)).toEqual(["a", "b"]);
    expect(toggleTag(["a", "b"], "c", 2)).toEqual(["a", "b"]);
  });
  it("같은 감정을 다시 누르면 고르지 않은 것으로", () => {
    expect(toggleEmotion("love", "love")).toBeNull();
    expect(toggleEmotion("love", "joy")).toBe("joy");
  });
});

describe("모아 센 수", () => {
  const emotions = [
    { key: "love", emoji: "😍", label: "좋아요" },
    { key: "joy", emoji: "😊", label: "즐거워요" },
    { key: "calm", emoji: "😌", label: "편안해요" },
  ];
  it("감정은 서버 목록 순서, 0 인 것은 빼기", () => {
    expect(emotionSummary({ calm: 1, love: 2, joy: 0 }, emotions)).toEqual([
      { key: "love", emoji: "😍", label: "좋아요", count: 2 },
      { key: "calm", emoji: "😌", label: "편안해요", count: 1 },
    ]);
  });
  it("태그는 많은 순, 같으면 가나다 순", () => {
    expect(tagSummary({ 지꺼지다: 1, 곱닥하다: 3, 아꼽다: 1, 없음: 0 })).toEqual([
      ["곱닥하다", 3],
      ["아꼽다", 1],
      ["지꺼지다", 1],
    ]);
  });
});

describe("mineFirst · reviewDate", () => {
  const r = (id: number, mine: boolean): Review => ({ id, kind: "festival", place_id: "x", body: "", emotion: null, tags: [], author: "ab**", mine, created_at: "", edited: false });
  it("내 글만 맨 위로, 나머지 순서는 그대로", () => {
    expect(mineFirst([r(1, false), r(2, true), r(3, false)]).map((x) => x.id)).toEqual([2, 1, 3]);
  });
  it("UTC → 제주 날짜(밤 3시 UTC 넘으면 다음 날)", () => {
    expect(reviewDate("2026-12-07T03:00:00+00:00")).toBe("2026.12.07");
    expect(reviewDate("2026-12-07T16:00:00+00:00")).toBe("2026.12.08");
    expect(reviewDate("엉터리")).toBe("");
  });
});

describe("reviewFailure (실패 까닭)", () => {
  it("상태 번호마다", () => {
    expect(reviewFailure(new UnauthorizedError("401"))).toBe("relogin");
    expect(reviewFailure(new ReviewError(400, "고운 말로"))).toBe("badWord");
    expect(reviewFailure(new ReviewError(400, null), "report")).toBe("ownReport");
    expect(reviewFailure(new ReviewError(409, null))).toBe("duplicate");
    expect(reviewFailure(new ReviewError(404, null))).toBe("gone");
    expect(reviewFailure(new ReviewError(422, null))).toBe("invalid");
  });
  it("서버가 꺼져 있으면(fetch 가 던진 오류) offline", () => {
    expect(reviewFailure(new TypeError("Failed to fetch"))).toBe("offline");
    expect(reviewFailure(new ReviewError(500, null))).toBe("offline");
  });
});
