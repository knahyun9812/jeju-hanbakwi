"use client";

// 브라우저에 지금 위치를 묻습니다(처음 한 번 + "내 위치" 버튼을 누를 때마다).
// 처음 물을 때 브라우저가 "위치 허용?" 창을 띄우고, 거절해도 지도는 제주 전체로 그대로 보입니다.
// 위치는 이 화면 안에서만 쓰고 서버로 보내지 않습니다.
import { useCallback, useEffect, useState } from "react";
import type { LocationResult } from "@/lib/myLocation";

// 오래 기다리지 않게 8초 안에 못 찾으면 포기하고, 10분 안에 찾아 둔 위치가 있으면 다시 쓰게 합니다.
const OPTIONS: PositionOptions = { timeout: 8000, maximumAge: 10 * 60 * 1000, enableHighAccuracy: false };

function askBrowser(): Promise<LocationResult> {
  return new Promise((resolve) => {
    if (typeof navigator === "undefined" || !navigator.geolocation) {
      resolve({ status: "unavailable" });
      return;
    }
    navigator.geolocation.getCurrentPosition(
      ({ coords }) => resolve({ status: "found", lat: coords.latitude, lng: coords.longitude }),
      (error) => resolve({ status: error.code === error.PERMISSION_DENIED ? "denied" : "unavailable" }),
      OPTIONS,
    );
  });
}

/** location: 아직 묻는 중이면 null. locate(): 다시 물어서 결과를 돌려줍니다. */
export function useMyLocation() {
  const [location, setLocation] = useState<LocationResult | null>(null);

  const locate = useCallback(async () => {
    const result = await askBrowser();
    setLocation(result);
    return result;
  }, []);

  // 처음 한 번 묻기. 답이 오기 전에 화면을 떠나면(지도가 사라지면) 결과를 버립니다.
  useEffect(() => {
    let alive = true;
    askBrowser().then((result) => {
      if (alive) setLocation(result);
    });
    return () => {
      alive = false;
    };
  }, []);

  return { location, locate };
}
