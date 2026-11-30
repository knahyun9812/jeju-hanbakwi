import { describe, expect, it } from "vitest";
import { INFO_SITES } from "./infoSites";

describe("INFO_SITES", () => {
  it("모두 https 주소이고 겹치지 않는다", () => {
    for (const site of INFO_SITES) {
      expect(site.url, site.name).toMatch(/^https:\/\//);
      expect(site.name.trim(), site.url).not.toBe("");
    }
    expect(new Set(INFO_SITES.map((s) => s.url)).size).toBe(INFO_SITES.length);
  });
});
