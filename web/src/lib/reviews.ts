// 방문 후기 계산. 화면 없이 테스트할 수 있는 순수 함수만 둡니다(불러오기 · 상태는 hooks/useReviews.ts).
// 쓰기 조건(로그인 + 이 기기에서 다녀온 곳)은 서버가 다녀온 기록을 모르므로 화면이 여기서 정해 막습니다.
import { ReviewError, UnauthorizedError, type Review, type ReviewEmotion } from "./api";

/**
 * 「등록」을 눌렀을 때 막아야 하는 까닭. null 이면 바로 보냅니다. 쓰기 칸은 늘 보이고, 막는 것은 누를 때만 알립니다.
 * off: 로그인 설정 없음 · checking: 로그인 확인 중 · login: 로그인 안 함
 * notVisited: 이 기기에서 「다녀왔어요」를 누르지 않은 곳(서버는 다녀온 기록을 모르므로 화면이 막음)
 */
export type SubmitBlock = "off" | "checking" | "login" | "notVisited";

export function submitBlock(input: { configured: boolean; checking: boolean; token: string | null; visited: boolean; editing: boolean }): SubmitBlock | null {
  if (!input.configured) return "off";
  if (input.checking) return "checking";
  if (!input.token) return "login";
  // 이미 쓴 글은 다녀온 기록을 되돌렸더라도 고칠 수 있어야 합니다.
  if (!input.visited && !input.editing) return "notVisited";
  return null;
}

/** 로그인하러 구글에 다녀오는 동안 쓰던 글을 잠시 맡겨 두는 곳(sessionStorage, 이 탭에서만) */
export function draftKey(kind: string, placeId: string): string {
  return `jeju-moment:review-draft:${kind}:${placeId}`;
}

export type ReviewDraft = { body: string; emotion: string | null; tags: string[] };

/** 맡겨 둔 글 → 초안. 비었거나 깨졌으면 null */
export function parseDraft(raw: string | null): ReviewDraft | null {
  if (!raw) return null;
  try {
    const v = JSON.parse(raw) as Partial<ReviewDraft>;
    if (typeof v.body !== "string") return null;
    return {
      body: v.body,
      emotion: typeof v.emotion === "string" ? v.emotion : null,
      tags: Array.isArray(v.tags) ? v.tags.filter((t): t is string => typeof t === "string") : [],
    };
  } catch {
    return null;
  }
}

/** 글이 보낼 수 있는지: 앞뒤 빈칸을 뺀 1 ~ max 자(서버 규칙과 같음) */
export function bodyProblem(body: string, max: number): "empty" | "long" | null {
  const length = body.trim().length;
  if (length === 0) return "empty";
  return length > max ? "long" : null;
}

/** 태그를 눌렀을 때: 있으면 빼고, 없으면 max 개까지만 더합니다. */
export function toggleTag(tags: string[], word: string, max: number): string[] {
  if (tags.includes(word)) return tags.filter((t) => t !== word);
  return tags.length >= max ? tags : [...tags, word];
}

/** 같은 감정을 다시 누르면 고르지 않은 것으로(감정은 고르지 않아도 됨) */
export function toggleEmotion(current: string | null, key: string): string | null {
  return current === key ? null : key;
}

/** 감정을 모아 센 수 → 서버 목록 순서대로, 0인 것은 빼고 [{emoji, label, count}] */
export function emotionSummary(counts: Record<string, number>, emotions: ReviewEmotion[]): (ReviewEmotion & { count: number })[] {
  return emotions.flatMap((e) => (counts[e.key] ? [{ ...e, count: counts[e.key] }] : []));
}

/** 태그를 모아 센 수 → 많은 순(같으면 가나다 순) [word, count] */
export function tagSummary(counts: Record<string, number>): [string, number][] {
  return Object.entries(counts)
    .filter(([, n]) => n > 0)
    .sort(([a, x], [b, y]) => y - x || a.localeCompare(b, "ko"));
}

/** 내 글을 맨 위로(고치기 · 지우기를 찾기 쉽게). 나머지는 서버 순서(최신 순) 그대로 */
export function mineFirst(items: Review[]): Review[] {
  return [...items.filter((r) => r.mine), ...items.filter((r) => !r.mine)];
}

/** "2026-12-07T03:00:00+00:00" → 제주 날짜 "2026.12.07" (서버는 UTC 로 줌) */
export function reviewDate(iso: string): string {
  const time = Date.parse(iso);
  if (Number.isNaN(time)) return "";
  const jeju = new Date(time + 9 * 60 * 60 * 1000);
  const pad = (n: number) => String(n).padStart(2, "0");
  return `${jeju.getUTCFullYear()}.${pad(jeju.getUTCMonth() + 1)}.${pad(jeju.getUTCDate())}`;
}

/** 쓰기 · 고치기 · 지우기 · 신고가 실패한 까닭 → brand.ts 의 REVIEW_TEXT.errors 열쇠 */
export type ReviewFailure = "relogin" | "badWord" | "ownReport" | "duplicate" | "invalid" | "gone" | "offline";

export function reviewFailure(error: unknown, action: "write" | "report" = "write"): ReviewFailure {
  if (error instanceof UnauthorizedError) return "relogin";
  if (!(error instanceof ReviewError)) return "offline";
  if (error.status === 400) return action === "report" ? "ownReport" : "badWord";
  if (error.status === 409) return "duplicate";
  if (error.status === 404) return "gone";
  if (error.status === 422) return "invalid";
  return "offline";
}
