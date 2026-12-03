// 갈 날 계산. 가고 싶은 곳마다 "언제 갈지" 날짜 하나를 이 브라우저(localStorage)에 둡니다.
// 내 캘린더에 갈 날을 찍으려고 만든 것입니다. 저장 모양은 {id: "2026-12-20"} — id 하나에 날짜 하나.
// 저장소를 읽고 쓰는 일은 hooks/usePlans.ts 가 하고, 여기는 화면 없이 테스트할 수 있는 순수 함수만 둡니다.

/** localStorage 에 쓰는 이름. 앱(shared_preferences)과 같은 이름 · 같은 JSON 모양을 씁니다. */
export const PLANS_KEY = "jeju-moment:plans";

/** id → 갈 날("2026-12-20") */
export type Plans = Record<string, string>;

const DAY = /^\d{4}-\d{2}-\d{2}$/;

/** 저장된 글 → 갈 날 표. 비었거나 깨진 값, 날짜가 이상한 칸은 버립니다(화면이 죽지 않게). */
export function parsePlans(raw: string | null): Plans {
  if (!raw) return {};
  try {
    const value: unknown = JSON.parse(raw);
    if (typeof value !== "object" || value === null || Array.isArray(value)) return {};
    const plans: Plans = {};
    for (const [id, date] of Object.entries(value)) {
      if (typeof date === "string" && DAY.test(date)) plans[id] = date;
    }
    return plans;
  } catch {
    return {};
  }
}

/** 갈 날을 정합니다(이미 있으면 바꿈). */
export function setPlan(plans: Plans, id: string, date: string): Plans {
  return { ...plans, [id]: date };
}

/** 갈 날을 지웁니다. */
export function clearPlan(plans: Plans, id: string): Plans {
  const rest = { ...plans };
  delete rest[id];
  return rest;
}
