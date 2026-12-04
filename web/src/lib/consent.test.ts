import { describe, expect, it } from "vitest";
import { CONSENT_VERSION, consentRecord, hasConsent } from "./consent";

describe("개인정보 동의 기록", () => {
  it("저장한 기록은 지금 버전 동의로 읽힌다", () => {
    const raw = consentRecord(new Date("2026-12-04T01:00:00Z"));
    expect(JSON.parse(raw)).toEqual({ version: CONSENT_VERSION, agreedAt: "2026-12-04T01:00:00.000Z" });
    expect(hasConsent(raw)).toBe(true);
  });

  it("없거나 깨진 기록은 동의 안 함", () => {
    expect(hasConsent(null)).toBe(false);
    expect(hasConsent("")).toBe(false);
    expect(hasConsent("{깨짐")).toBe(false);
    expect(hasConsent("[]")).toBe(false);
    expect(hasConsent("null")).toBe(false);
  });

  it("예전 버전 동의는 다시 묻는다", () => {
    expect(hasConsent(JSON.stringify({ version: "2020-01-01", agreedAt: "2020-01-01T00:00:00Z" }))).toBe(false);
  });
});
