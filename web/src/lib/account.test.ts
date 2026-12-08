import { describe, expect, it } from "vitest";

import { maskedName } from "./account";

describe("maskedName", () => {
  it("이메일 앞 두 글자 + ** 만 보인다(서버 후기 작성자 이름과 같음)", () => {
    expect(maskedName("jejulover@gmail.com")).toBe("je**");
  });

  it("앞부분이 한 글자면 그 한 글자만", () => {
    expect(maskedName("a@b.com")).toBe("a**");
  });

  it("이메일이 없으면 익명", () => {
    expect(maskedName(null)).toBe("익명**");
    expect(maskedName("")).toBe("익명**");
  });
});
