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
