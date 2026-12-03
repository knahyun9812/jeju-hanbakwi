// 도움말 챗봇의 대화 줄을 만드는 순수 함수. 화면 없이 테스트하려고 hooks · components 와 나눴습니다.
// 사용자가 고른 것(picks)만 저장하고, 말풍선 목록과 아래 선택지는 매번 여기서 계산합니다.
import { HELP_TEXT } from "./brand";
import type { HelpAiOutcome } from "./helpAi";

export type HelpTopic = (typeof HELP_TEXT.topics)[number];
export type HelpTopicId = HelpTopic["id"];
export type HelpStatus = keyof typeof HELP_TEXT.status;
export type HelpLink = { href: string; label: string };

/** 사용자가 누른 것 하나: 목차(topic) · 그 안의 질문(question 번호) · 처음 목차로(topic = null) */
export type HelpPick = { topic: HelpTopicId | null; question?: number };

/** AI 에게 직접 물은 것 하나: 질문 · 결과 · (ok 일 때) 답 */
export type HelpAiTurn = { ask: string; outcome: HelpAiOutcome; answer?: string };

/** 대화에 쌓이는 것: 목차 고르기 또는 AI 질문 */
export type HelpEntry = HelpPick | HelpAiTurn;

function isAiTurn(entry: HelpEntry): entry is HelpAiTurn {
  return "ask" in entry;
}

/** AI 결과 → 봇 말풍선 글. ok 가 아니면 정해 둔 안내(brand.ts) */
const AI_OUTCOME_TEXT: Record<Exclude<HelpAiOutcome, "ok">, string> = {
  limit: HELP_TEXT.ai.limit,
  bad_key: HELP_TEXT.ai.badKey,
  unavailable: HELP_TEXT.ai.unavailable,
  relogin: HELP_TEXT.ai.relogin,
  offline: HELP_TEXT.ai.offline,
};

export type HelpMessage = {
  from: "bot" | "me";
  text: string;
  status?: HelpStatus;
  link?: HelpLink | null;
  /** AI 가 만든 답이면 true(「AI 답변 · 참고용」 표시) */
  ai?: boolean;
};

/** 아래 선택지 버튼 하나 */
export type HelpChoice = { label: string; pick: HelpPick };

export function findTopic(id: HelpTopicId | null, topics: readonly HelpTopic[] = HELP_TEXT.topics): HelpTopic | null {
  return topics.find((t) => t.id === id) ?? null;
}

/** 고른 순서대로 말풍선을 쌓습니다. 맨 처음은 언제나 인사말. 없는 번호는 건너뜁니다(저장된 값이 낡았을 때 화면이 죽지 않게). */
export function helpThread(picks: readonly HelpEntry[], topics: readonly HelpTopic[] = HELP_TEXT.topics): HelpMessage[] {
  const thread: HelpMessage[] = [{ from: "bot", text: HELP_TEXT.greeting }];
  for (const pick of picks) {
    if (isAiTurn(pick)) {
      thread.push({ from: "me", text: pick.ask });
      // 답이 빈 글자로 오면 unavailable 처럼 안내(빈 말풍선을 그리지 않게)
      if (pick.outcome === "ok" && pick.answer) thread.push({ from: "bot", text: pick.answer, ai: true });
      else thread.push({ from: "bot", text: AI_OUTCOME_TEXT[pick.outcome === "ok" ? "unavailable" : pick.outcome] });
      continue;
    }
    if (pick.topic === null) {
      thread.push({ from: "me", text: HELP_TEXT.backToTopics }, { from: "bot", text: HELP_TEXT.again });
      continue;
    }
    const topic = findTopic(pick.topic, topics);
    if (!topic) continue;
    if (pick.question === undefined) {
      thread.push({ from: "me", text: topic.title }, { from: "bot", text: topic.summary, link: topic.link });
      continue;
    }
    const item = topic.questions[pick.question];
    if (!item) continue;
    thread.push({ from: "me", text: item.q }, { from: "bot", text: item.a, status: item.status });
  }
  return thread;
}

/** 지금 보고 있는 목차: 마지막으로 고른 것의 topic(처음 목차로를 눌렀으면 null). AI 질문은 목차를 바꾸지 않습니다. */
export function currentTopic(picks: readonly HelpEntry[]): HelpTopicId | null {
  for (let i = picks.length - 1; i >= 0; i--) {
    const pick = picks[i];
    if (!isAiTurn(pick)) return pick.topic;
  }
  return null;
}

/** 아래 선택지: 목차 밖이면 다섯 목차, 목차 안이면 그 질문들 + 처음 목차로 */
export function helpChoices(picks: readonly HelpEntry[], topics: readonly HelpTopic[] = HELP_TEXT.topics): HelpChoice[] {
  const topic = findTopic(currentTopic(picks), topics);
  if (!topic) return topics.map((t) => ({ label: t.title, pick: { topic: t.id } }));
  return [
    ...topic.questions.map((item, i) => ({ label: item.q, pick: { topic: topic.id, question: i } })),
    { label: HELP_TEXT.backToTopics, pick: { topic: null } },
  ];
}
