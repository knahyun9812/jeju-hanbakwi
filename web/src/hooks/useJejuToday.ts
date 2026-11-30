"use client";

// 오늘 날짜(제주 시간, "2026-11-30")를 돌려줍니다. 서버에서 미리 그릴 때는 null(아직 모름)입니다.
// 화면은 빌드할 때 미리 만들어 두므로, 날짜를 서버에서 세면 빌드한 날로 굳어 버립니다.
// 이번 달이 필요하면 lib/festivals.ts 의 monthOf(today) 로 꺼냅니다.
import { useSyncExternalStore } from "react";
import { jejuToday } from "@/lib/festivals";

// 날짜는 바뀔 때 알려 주는 곳이 없어서 구독할 것이 없습니다(자정을 넘기면 새로고침해야 바뀝니다).
const subscribeNothing = () => () => {};

export function useJejuToday(): string | null {
  return useSyncExternalStore(subscribeNothing, () => jejuToday(new Date()), () => null);
}
