// 문화생활 화면 조건 줄 아래 "오늘 날씨" 한 줄: "제주시 맑음 8° ~ 12°". 비 소식은 RainNotice 가 따로 알려 줍니다.
// 날씨를 못 받았으면(서버 · 날씨 서비스 오류) 아무것도 그리지 않습니다.
import { CloudRain, Sun } from "lucide-react";
import { todaySummary, type Weather } from "@/lib/weather";

export function WeatherLine({ weather, today }: { weather: Weather | null; today: string | null }) {
  const summary = weather && today ? todaySummary(weather, today) : null;
  if (!summary) return null;
  const rainy = weather?.rainy_today ?? false;
  return (
    <p className="flex items-center gap-2 text-sm font-semibold">
      {rainy ? <CloudRain size={18} className="text-secondary" aria-hidden="true" /> : <Sun size={18} className="text-primary" aria-hidden="true" />}
      오늘 {summary}
    </p>
  );
}
