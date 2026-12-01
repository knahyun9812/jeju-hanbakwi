"use client";

// 서버(GET /weather)에서 제주 날씨를 불러옵니다. 실패하면 weather 가 null 로 남고, 화면은 날씨 안내만 빼고 그대로 그립니다.
import { useEffect, useState } from "react";
import { fetchWeather } from "@/lib/api";
import type { Weather } from "@/lib/weather";

export function useWeather() {
  const [weather, setWeather] = useState<Weather | null>(null);

  useEffect(() => {
    const controller = new AbortController();
    fetchWeather(controller.signal)
      .then(setWeather)
      .catch(() => {}); // 날씨는 덤이라 실패해도 조용히 넘어갑니다
    return () => controller.abort();
  }, []);

  return weather;
}
