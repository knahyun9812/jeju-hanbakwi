"use client";

// 홈 첫머리의 날씨 띠: "제주시 맑음 8° ~ 12°" + 이번 주말 문화생활 보기. 오늘 비 소식이면 실내 행사로 안내합니다.
// 날씨를 못 받으면(서버 · 날씨 서비스 오류) 이번 주말 링크만 보여 줍니다.
import Link from "next/link";
import { CloudRain, Sun } from "lucide-react";
import { useJejuToday } from "@/hooks/useJejuToday";
import { useWeather } from "@/hooks/useWeather";
import { WHEN_TEXT } from "@/lib/brand";
import { todaySummary } from "@/lib/weather";

export function WeatherStrip() {
  const weather = useWeather();
  const today = useJejuToday();
  const summary = weather && today ? todaySummary(weather, today) : null;
  const rainy = weather?.rainy_today ?? false;

  return (
    <div
      className={`flex flex-wrap items-center gap-x-4 gap-y-2 rounded-card border p-4 text-sm ${
        rainy ? "border-secondary/40 bg-secondary/10" : "border-line bg-surface"
      }`}
    >
      {summary && (
        <p className="flex items-center gap-2 font-semibold">
          {rainy ? <CloudRain size={18} className="text-secondary" aria-hidden="true" /> : <Sun size={18} className="text-primary" aria-hidden="true" />}
          {summary}
        </p>
      )}
      {rainy && <p className="min-w-0 flex-1 text-muted">{WHEN_TEXT.homeRain}</p>}
      <div className="flex flex-wrap gap-3">
        {rainy && (
          <Link href="/festivals?when=today&indoor=1" className="font-semibold text-secondary underline">
            {WHEN_TEXT.homeRainLink}
          </Link>
        )}
        <Link href="/festivals?when=weekend" className="font-semibold text-secondary underline">
          {WHEN_TEXT.homeWeekendLink}
        </Link>
      </div>
    </div>
  );
}
