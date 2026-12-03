// 다녀온 곳 계산. 하트(가고 싶은 곳)와 따로, "어디를 언제 다녀왔는지"를 이 브라우저(localStorage)에 둡니다.
// 날짜를 함께 두는 까닭: 내 캘린더에 다녀온 날을 찍으려고요.
// 저장소를 읽고 쓰는 일은 hooks/useVisited.ts 가 하고, 여기는 화면 없이 테스트할 수 있는 순수 함수만 둡니다.

/** localStorage 에 쓰는 이름. 앱(shared_preferences)과 같은 이름을 씁니다. */
export const VISITED_KEY = "jeju-moment:visited";

/** 다녀온 기록 한 줄: 무엇(id)을 언제(제주 날짜 "2026-12-03") 다녀왔는지 */
export type Visit = { id: string; date: string };

const DAY = /^\d{4}-\d{2}-\d{2}$/;

/** 저장된 글 → 기록 목록. 비었거나 깨진 줄은 버립니다(화면이 죽지 않게). 같은 id 는 앞의 것만 */
export function parseVisited(raw: string | null): Visit[] {
  if (!raw) return [];
  try {
    const value: unknown = JSON.parse(raw);
    if (!Array.isArray(value)) return [];
    const seen = new Set<string>();
    return value.flatMap((v) => {
      if (typeof v !== "object" || v === null) return [];
      const { id, date } = v as Record<string, unknown>;
      if (typeof id !== "string" || typeof date !== "string" || !DAY.test(date) || seen.has(id)) return [];
      seen.add(id);
      return [{ id, date }];
    });
  } catch {
    return [];
  }
}

/** 다녀왔어요: 맨 앞에 기록합니다. 이미 있으면 날짜만 새로(최근에 기록한 것이 위) */
export function markVisited(visits: Visit[], id: string, date: string): Visit[] {
  return [{ id, date }, ...visits.filter((v) => v.id !== id)];
}

/** 되돌리기: 다녀온 기록에서 뺍니다. */
export function unmarkVisited(visits: Visit[], id: string): Visit[] {
  return visits.filter((v) => v.id !== id);
}

/** 가고 싶은 곳 = 하트 목록에서 이미 다녀온 곳을 뺀 것(하트를 다시 눌러도 두 곳에 겹쳐 보이지 않게) */
export function wishIds(favorites: string[], visits: Visit[]): string[] {
  const done = new Set(visits.map((v) => v.id));
  return favorites.filter((id) => !done.has(id));
}
