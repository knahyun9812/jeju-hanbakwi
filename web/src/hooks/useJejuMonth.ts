"use client";

// 이번 달(제주 시간)을 돌려줍니다. 서버에서 미리 그릴 때는 null(아직 모름)입니다.
// 화면은 빌드할 때 미리 만들어 두므로, 달을 서버에서 세면 빌드한 달로 굳어 버립니다.
import { useSyncExternalStore } from "react";
import { jejuMonth } from "@/lib/festivals";

// 달은 바뀔 때 알려 주는 곳이 없어서 구독할 것이 없습니다(달이 바뀌면 새로고침해야 바뀝니다).
const subscribeNothing = () => () => {};

export function useJejuMonth(): number | null {
  return useSyncExternalStore(subscribeNothing, () => jejuMonth(new Date()), () => null);
}
