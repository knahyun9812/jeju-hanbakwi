// 도움말 AI 자유 질문의 계산(순수 함수). 화면 없이 테스트하려고 hooks · components 와 나눴습니다.
// 서버 부르기는 lib/api.ts, 상태 · 저장소는 hooks/useHelpAi.ts 가 합니다.
import type { HelpAskStatus } from "./api";

/** 서버가 받는 질문 길이(docs/api.md: 앞뒤 빈칸을 뺀 1 ~ 200자) */
export const QUESTION_MAX = 200;

/** 본인 Gemini 키를 두는 브라우저 저장소 이름. 앱도 같은 이름을 씁니다. 서버에는 저장하지 않습니다. */
export const GEMINI_KEY_STORAGE = "jeju-moment:gemini-key";

/** 질문 한 번의 결과: 서버 status 4가지 + 다시 로그인(401) · 서버에 닿지 않음 */
export type HelpAiOutcome = HelpAskStatus | "relogin" | "offline";

/** 패널 아래 칸에 무엇을 보일지 */
export type HelpAiMode = "off" | "checking" | "login" | "key" | "ask";

export function questionProblem(text: string): "empty" | "long" | null {
  const q = text.trim();
  if (!q) return "empty";
  return q.length > QUESTION_MAX ? "long" : null;
}

/**
 * 보내기 버튼을 누를 수 있는지. 보내는 중이면 잠그고(연달아 보내기 막기),
 * 방금 답을 받은 질문과 똑같으면 다시 보내지 않습니다(무료 횟수를 헛되이 쓰지 않게).
 */
export function canSend(text: string, sending: boolean, lastAnswered: string | null = null): boolean {
  return !sending && questionProblem(text) === null && text.trim() !== lastAnswered;
}

/** 본인 키를 보낼지: 키가 있고, 무료가 남았다고 확인되지 않았을 때만(무료부터 쓰게). */
export function shouldSendOwnKey(key: string | null, freeLeft: number | null): boolean {
  return Boolean(key) && (freeLeft === null || freeLeft <= 0);
}

/** 키 입력칸 → 저장할 값. 빈칸뿐이면 null(저장하지 않음) */
export function cleanKey(text: string): string | null {
  const key = text.trim();
  return key ? key : null;
}

/** 결과 뒤에 키 입력칸을 열어야 하는지 */
export function needsKey(outcome: HelpAiOutcome): boolean {
  return outcome === "limit" || outcome === "bad_key";
}

/**
 * 지금 아래 칸: 설정 없음 → 세션 확인 중 → 로그인 필요 → 키 필요 → 질문 입력.
 * 키 필요: 방금 limit · bad_key 를 받았거나, 무료 0번인데 저장한 키가 없을 때(보내 봐야 limit 이라).
 */
export function helpAiMode(state: {
  configured: boolean;
  checking: boolean;
  token: string | null;
  askKey: boolean;
  freeLeft: number | null;
  hasKey: boolean;
}): HelpAiMode {
  if (!state.configured) return "off";
  if (state.checking) return "checking";
  if (!state.token) return "login";
  return state.askKey || (state.freeLeft === 0 && !state.hasKey) ? "key" : "ask";
}
