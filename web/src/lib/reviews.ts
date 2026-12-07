// 방문 후기 계산. 화면 없이 테스트할 수 있는 순수 함수만 둡니다(불러오기 · 상태는 hooks/useReviews.ts).
// 쓰기 조건(로그인 + 이 기기에서 다녀온 곳)은 서버가 다녀온 기록을 모르므로 화면이 여기서 정해 막습니다.
import { ReviewError, UnauthorizedError, type Review, type ReviewEmotion } from "./api";

/**
 * 후기 칸 아래쪽(쓰기 자리)에 무엇을 그릴지.
 * off: 로그인 설정 없음 · checking: 로그인 확인 중 · login: 로그인 안 함
 * notVisited: 로그인했지만 이 기기에서 「다녀왔어요」를 누르지 않은 곳 · mine: 이미 쓴 글이 있음(고치기) · write: 새로 쓰기
 */
export type ReviewMode = "off" | "checking" | "login" | "notVisited" | "mine" | "write";

export function reviewMode(input: { configured: boolean; checking: boolean; token: string | null; visited: boolean; hasMine: boolean }): ReviewMode {
  if (!input.configured) return "off";
  if (input.checking) return "checking";
  if (!input.token) return "login";
  // 이미 쓴 글은 다녀온 기록을 되돌렸더라도 고치거나 지울 수 있어야 합니다.
  if (input.hasMine) return "mine";
  return input.visited ? "write" : "notVisited";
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
