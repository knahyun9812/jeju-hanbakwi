// 날씨(서버 GET /weather, docs/api.md)로 "그날 비 소식이 있는지" 계산합니다. 서버와 같은 규칙(비 · 눈 또는 강수 확률 60% 이상).
export type WeatherDay = {
  date: string;
  label: string; // 맑음 · 흐림 · 비 · 눈 · 안개
  icon: "sun" | "cloud" | "rain" | "snow" | "fog";
  temp_min: number;
  temp_max: number;
  rain_prob: number;
};
export type Weather = { rainy_today: boolean; message: string; areas: { area: string; days: WeatherDay[] }[] };

export const RAIN_PROB = 60;

export function isRainy(day: Pick<WeatherDay, "icon" | "rain_prob">): boolean {
  return day.icon === "rain" || day.icon === "snow" || day.rain_prob >= RAIN_PROB;
}

/** 고른 날들 중 비 소식이 있는 첫 날(지역 · 확률 포함). 예보(4일) 밖이면 모름 → null */
export function rainOn(weather: Weather, days: string[]): { date: string; area: string; label: string; rainProb: number } | null {
  for (const date of days) {
    for (const { area, days: forecast } of weather.areas) {
      const day = forecast.find((d) => d.date === date);
      if (day && isRainy(day)) return { date, area, label: day.label, rainProb: day.rain_prob };
    }
  }
  return null;
}

/** 오늘 날씨 한 줄: "제주시 맑음 8° ~ 12°" (오늘 예보가 없으면 null) */
export function todaySummary(weather: Weather, today: string): string | null {
  const area = weather.areas[0];
  const day = area?.days.find((d) => d.date === today);
  if (!area || !day) return null;
  return `${area.area} ${day.label} ${Math.round(day.temp_min)}° ~ ${Math.round(day.temp_max)}°`;
}
