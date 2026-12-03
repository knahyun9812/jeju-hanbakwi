// 나만의 리스트(즐겨찾기) 계산. 담은 행사 id 목록을 이 브라우저(localStorage)에 둡니다.
// 로그인 없이 쓰는 대신, 다른 기기 · 다른 브라우저와는 리스트가 따로입니다(docs/design.md).
// 저장소를 읽고 쓰는 일은 hooks/useFavorites.ts 가 하고, 여기는 화면 없이 테스트할 수 있는 순수 함수만 둡니다.
import type { Festival } from "./festivals";

/** localStorage 에 쓰는 이름. 앱(shared_preferences)과 같은 이름을 씁니다. */
export const FAVORITES_KEY = "jeju-moment:favorites";

/** 저장된 글 → id 목록. 비었거나 깨졌으면 빈 목록(화면이 죽지 않게) */
export function parseFavorites(raw: string | null): string[] {
  if (!raw) return [];
  try {
    const value: unknown = JSON.parse(raw);
    if (!Array.isArray(value)) return [];
    return [...new Set(value.filter((v): v is string => typeof v === "string"))];
  } catch {
    return [];
  }
}

/** 하트 누르기: 담겨 있으면 빼고, 아니면 맨 앞에 담습니다(최근에 담은 것이 위). */
export function toggleFavorite(ids: string[], id: string): string[] {
  return ids.includes(id) ? ids.filter((x) => x !== id) : [id, ...ids];
}

/**
 * 담은 순서대로 찾기. 서버 목록에 없는 id(끝나서 빠진 것)는 건너뜁니다.
 * 문화생활(Festival)과 특별한 제주(LocalPlace)가 같은 목록에 담기므로 id 만 보고 찾습니다.
 */
export function pickFavorites<T extends Pick<Festival, "id">>(festivals: T[], ids: string[]): T[] {
  const byId = new Map(festivals.map((f) => [f.id, f]));
  return ids.flatMap((id) => byId.get(id) ?? []);
}
