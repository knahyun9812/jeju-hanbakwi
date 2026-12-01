import { describe, expect, it } from "vitest";
import { isRainy, rainOn, todaySummary, type Weather } from "./weather";

const day = (date: string, icon: "sun" | "rain" | "cloud", rain_prob: number, label = "맑음") =>
  ({ date, label, icon, temp_min: 7.6, temp_max: 12.4, rain_prob });
const weather: Weather = {
  rainy_today: false,
  message: "",
  areas: [
    { area: "제주시", days: [day("2026-12-01", "sun", 2), day("2026-12-02", "cloud", 94, "흐림"), day("2026-12-03", "rain", 96, "비")] },
    { area: "서귀포시", days: [day("2026-12-01", "sun", 6), day("2026-12-02", "cloud", 55, "흐림")] },
  ],
};

describe("날씨", () => {
  it("비 · 눈이거나 강수 확률 60% 이상이면 비 소식", () => {
    expect(isRainy({ icon: "cloud", rain_prob: 60 })).toBe(true);
    expect(isRainy({ icon: "sun", rain_prob: 59 })).toBe(false);
  });
  it("고른 날 중 비 소식이 있는 첫 날 · 지역", () => {
    expect(rainOn(weather, ["2026-12-01"])).toBeNull();
    expect(rainOn(weather, ["2026-12-01", "2026-12-02"])).toEqual({ date: "2026-12-02", area: "제주시", label: "흐림", rainProb: 94 });
    expect(rainOn(weather, ["2026-12-20"])).toBeNull(); // 예보 밖은 모름
  });
  it("오늘 한 줄", () => {
    expect(todaySummary(weather, "2026-12-01")).toBe("제주시 맑음 8° ~ 12°");
    expect(todaySummary(weather, "2026-12-30")).toBeNull();
  });
});
