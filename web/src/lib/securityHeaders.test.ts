import { describe, expect, it } from "vitest";

import { SECURITY_HEADERS } from "./securityHeaders";

const get = (key: string) => SECURITY_HEADERS.find((h) => h.key === key)?.value;

describe("SECURITY_HEADERS", () => {
  it("다른 사이트 안에 넣기(클릭재킹)를 막는다", () => {
    expect(get("Content-Security-Policy")).toContain("frame-ancestors 'none'");
    expect(get("X-Frame-Options")).toBe("DENY");
  });

  it("파일 종류 짐작 · 주소 흘리기를 막는다", () => {
    expect(get("X-Content-Type-Options")).toBe("nosniff");
    expect(get("Referrer-Policy")).toBe("strict-origin-when-cross-origin");
  });

  it("「내 주변」 위치는 우리 사이트에만 허락한다", () => {
    expect(get("Permissions-Policy")).toContain("geolocation=(self)");
  });

  it("화면을 깨뜨릴 수 있는 script-src 는 넣지 않는다", () => {
    expect(get("Content-Security-Policy")).not.toContain("script-src");
  });
});
