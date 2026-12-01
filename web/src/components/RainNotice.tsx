// 고른 날(언제든이면 오늘)에 비 소식이 있으면 "실내만 보기"를 권하는 띠. 날씨를 못 받았거나 맑으면 아무것도 그리지 않습니다.
import { CloudRain } from "lucide-react";
import { WHEN_TEXT } from "@/lib/brand";
import { rainOn, type Weather } from "@/lib/weather";
import { shortDay } from "@/lib/when";

type Props = { weather: Weather | null; days: string[] | null; indoorOnly: boolean; onIndoorOnly: (on: boolean) => void };

export function RainNotice({ weather, days, indoorOnly, onIndoorOnly }: Props) {
  if (!weather || !days) return null;
  const rain = rainOn(weather, days);
  if (!rain) return null;
  return (
    <div role="note" className="flex flex-wrap items-center gap-3 rounded-card border border-secondary/40 bg-secondary/10 p-4 text-sm">
      <CloudRain size={20} className="shrink-0 text-secondary" aria-hidden="true" />
      <p className="min-w-0 flex-1">{WHEN_TEXT.rain(shortDay(rain.date), rain.area, rain.rainProb)}</p>
      {!indoorOnly && (
        <button
          type="button"
          onClick={() => onIndoorOnly(true)}
          className="rounded-pill bg-secondary px-4 py-2 text-sm font-semibold text-white hover:opacity-90"
        >
          {WHEN_TEXT.rainButton}
        </button>
      )}
    </div>
  );
}
