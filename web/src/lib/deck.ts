// 문화생활 탭의 카드 묶음(옆으로 넘기기)에서 "지금 몇 번째 카드인지"를 스크롤 위치로 셉니다.
// 화면 없이 테스트하려고 컴포넌트와 떼어 둡니다.

/**
 * scrollLeft: 지금 스크롤 위치, maxScroll: 끝까지 밀었을 때 위치, step: 카드 한 장 너비 + 사이 간격, count: 카드 수.
 * 끝까지 밀면 마지막 카드(마지막 몇 장은 왼쪽 끝에 붙지 못해서 따로 봄).
 */
export function deckIndex(scrollLeft: number, maxScroll: number, step: number, count: number): number {
  if (count <= 0 || step <= 0) return 0;
  if (maxScroll > 0 && scrollLeft >= maxScroll - 2) return count - 1;
  return Math.min(count - 1, Math.max(0, Math.round(scrollLeft / step)));
}

/** "3 / 32" */
export function deckCounter(index: number, count: number): string {
  return count === 0 ? "0 / 0" : `${index + 1} / ${count}`;
}

/** 한 장에 위아래 두 카드씩 묶기: [a, b, c] → [[a, b], [c]] */
export function pairs<T>(items: T[]): T[][] {
  const out: T[][] = [];
  for (let i = 0; i < items.length; i += 2) out.push(items.slice(i, i + 2));
  return out;
}

/** 두 장씩 묶은 묶음의 번호: page 0 · 12곳 → "1–2 / 12", 마지막이 한 장이면 "11 / 11" */
export function pairCounter(page: number, count: number): string {
  if (count === 0) return "0 / 0";
  const first = page * 2 + 1;
  const last = Math.min(first + 1, count);
  return first === last ? `${first} / ${count}` : `${first}–${last} / ${count}`;
}
