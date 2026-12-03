import { describe, expect, it } from "vitest";
import { HELP_TEXT } from "./brand";
import { currentTopic, helpChoices, helpThread } from "./helpBot";

describe("helpThread", () => {
  it("아무것도 안 골랐으면 인사말 하나", () => {
    expect(helpThread([])).toEqual([{ from: "bot", text: HELP_TEXT.greeting }]);
  });
  it("목차를 고르면 내 말풍선(제목) + 탭 설명과 바로 가기", () => {
    const thread = helpThread([{ topic: "culture" }]);
    expect(thread[1]).toEqual({ from: "me", text: "문화생활" });
    expect(thread[2].text).toContain("문화생활 검색 및 참여 정보 안내");
    expect(thread[2].link?.href).toBe("/culture");
  });
  it("질문을 고르면 정해 둔 답과 상태(준비 중 등)", () => {
    const thread = helpThread([{ topic: "my" }, { topic: "my", question: 1 }]);
    const last = thread[thread.length - 1];
    expect(thread[thread.length - 2].text).toBe("후기는 어떻게 써요?");
    expect(last.status).toBe("soon");
  });
  it("처음 목차로", () => {
    const thread = helpThread([{ topic: "home" }, { topic: null }]);
    expect(thread.slice(-2)).toEqual([
      { from: "me", text: HELP_TEXT.backToTopics },
      { from: "bot", text: HELP_TEXT.again },
    ]);
  });
  it("없는 질문 번호는 건너뜀", () => {
    expect(helpThread([{ topic: "faq", question: 99 }])).toHaveLength(1);
  });
});

describe("helpChoices", () => {
  it("처음에는 다섯 목차", () => {
    expect(helpChoices([]).map((c) => c.label)).toEqual(["홈", "문화생활", "특별한 제주", "나만의 리스트", "자주 묻는 질문"]);
  });
  it("목차 안에서는 그 질문들 + 처음 목차로", () => {
    const choices = helpChoices([{ topic: "faq" }]);
    expect(choices).toHaveLength(5);
    expect(choices[3].label).toContain("순환버스");
    expect(choices[4].pick).toEqual({ topic: null });
  });
  it("처음 목차로를 누르면 다시 다섯 목차", () => {
    expect(currentTopic([{ topic: "home" }, { topic: null }])).toBeNull();
    expect(helpChoices([{ topic: "home" }, { topic: null }])).toHaveLength(5);
  });
});

describe("HELP_TEXT 목차", () => {
  it("모든 목차에 질문이 있고, 없는 기능은 soon/partial 로 표시", () => {
    for (const topic of HELP_TEXT.topics) expect(topic.questions.length).toBeGreaterThan(0);
    // 목차마다 글자 그대로의 타입이라 한 모양으로 넓혀서 모읍니다
    const all: { q: string; status: string }[] = HELP_TEXT.topics.flatMap((t) => [...t.questions] as { q: string; status: string }[]);
    const soon = all.filter((q) => q.status === "soon");
    expect(soon.map((q) => q.q)).toEqual(
      expect.arrayContaining(["후기는 어떻게 써요?", "관광지 순환버스 정보가 있나요?", "인기 · 신규 추천이 있나요?"]),
    );
  });
});
