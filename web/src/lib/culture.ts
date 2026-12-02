// 홈 "분야별로 보기"(아홉 칸 숫자)와 지도 범례에 쓰는 계산.
// 화면 없이 테스트하려고 컴포넌트와 떼어 둡니다.
import { GENRES, isDated, isEnded, isShownNow, type Festival, type FestivalGenre } from "./festivals";

/** 칸마다 개수(끝난 것은 빼고). 버튼 옆 숫자와 "전체 보기 n곳"에 씁니다. */
export function countByGenre(festivals: Festival[], today: string): Record<FestivalGenre, number> {
  const counts = Object.fromEntries(GENRES.map(({ genre }) => [genre, 0])) as Record<FestivalGenre, number>;
  for (const f of festivals) if (!isEnded(f, today) && isShownNow(f, today)) counts[f.genre] += 1;
  return counts;
}

/** 지도 범례의 핀 모양별 개수(축제 · 스포츠 = 동그라미, 날짜가 정해진 것 = 둥근 네모). 끝난 것 · 지도에 없는 문화공간은 뺍니다. */
export function countPinShapes(festivals: Festival[], today: string): { yearly: number; dated: number } {
  const shown = festivals.filter((f) => f.kind !== "space" && !isEnded(f, today) && isShownNow(f, today));
  const dated = shown.filter(isDated).length;
  return { yearly: shown.length - dated, dated };
}
