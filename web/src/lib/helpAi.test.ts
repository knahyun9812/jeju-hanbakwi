import { describe, expect, it } from "vitest";
import { canSend, cleanKey, helpAiMode, needsKey, questionProblem, shouldSendOwnKey } from "./helpAi";

describe("questionProblem", () => {
  it("빈칸만 있으면 empty", () => expect(questionProblem("   ")).toBe("empty"));
  it("앞뒤 빈칸을 빼고 200자까지는 괜찮음", () => expect(questionProblem(` ${"가".repeat(200)} `)).toBeNull());
  it("201자는 long", () => expect(questionProblem("가".repeat(201))).toBe("long"));
});

describe("canSend", () => {
  it("보내는 중이면 잠금", () => expect(canSend("후기는요?", true)).toBe(false));
  it("방금 답 받은 질문과 같으면 다시 안 보냄", () => expect(canSend(" 후기는요? ", false, "후기는요?")).toBe(false));
  it("다른 질문은 보냄", () => expect(canSend("주차는요?", false, "후기는요?")).toBe(true));
  it("빈 질문은 못 보냄", () => expect(canSend("", false)).toBe(false));
});

describe("shouldSendOwnKey", () => {
  it("무료가 남았으면 키를 보내지 않음(무료부터)", () => expect(shouldSendOwnKey("AIza", 2)).toBe(false));
  it("무료를 다 썼으면 키를 보냄", () => expect(shouldSendOwnKey("AIza", 0)).toBe(true));
  it("남은 횟수를 모르면 키를 보냄", () => expect(shouldSendOwnKey("AIza", null)).toBe(true));
  it("키가 없으면 안 보냄", () => expect(shouldSendOwnKey(null, 0)).toBe(false));
});

describe("cleanKey · needsKey", () => {
  it("빈칸뿐인 키는 저장 안 함", () => expect(cleanKey("  ")).toBeNull());
  it("앞뒤 빈칸 정리", () => expect(cleanKey(" AIza1 ")).toBe("AIza1"));
  it("limit · bad_key 뒤에 키 입력", () => {
    expect(needsKey("limit")).toBe(true);
    expect(needsKey("bad_key")).toBe(true);
    expect(needsKey("unavailable")).toBe(false);
  });
});

describe("helpAiMode", () => {
  const base = { configured: true, checking: false, token: "t", askKey: false, freeLeft: 2, hasKey: false };
  it("설정이 없으면 off", () => expect(helpAiMode({ ...base, configured: false })).toBe("off"));
  it("세션 확인 중", () => expect(helpAiMode({ ...base, checking: true })).toBe("checking"));
  it("토큰이 없으면 login", () => expect(helpAiMode({ ...base, token: null })).toBe("login"));
  it("키가 필요하면 key", () => expect(helpAiMode({ ...base, askKey: true })).toBe("key"));
  it("무료 0번인데 키가 없으면 key", () => expect(helpAiMode({ ...base, freeLeft: 0 })).toBe("key"));
  it("무료 0번이어도 키가 있으면 ask", () => expect(helpAiMode({ ...base, freeLeft: 0, hasKey: true })).toBe("ask"));
  it("그 밖에는 ask",() => expect(helpAiMode(base)).toBe("ask"));
});
