// 홈 지도 아래 "분야별로 보기"(전시·예술 · 공연·음악 … 팝업 아홉 칸)에 쓰는 계산.
// 화면 없이 테스트하려고 컴포넌트와 떼어 둡니다.
import { ALWAYS_OPEN_LABEL, cardBadge, GENRES, isDated, isEnded, isShownNow, monthOf, monthsUntil, periodLabel, SPORT_WINDOW_MONTHS, type Festival, type FestivalGenre } from "./festivals";
import { popupStatusText, upcomingPopups } from "./popups";

/**
 * 그 칸에서 홈에 먼저 보여 줄 것들. 한 칸에 날짜가 정해진 행사와 해마다 열리는 행사가 섞일 수 있어(전통·역사 = 전시 + 축제)
 * 날짜가 정해진 것을 먼저, 해마다 열리는 것을 뒤에 둡니다.
 *  - 날짜가 정해진 것(팝업 · 전시 · 공연): 지금 열려 있는 것(곧 끝나는 것부터) → 한 달 안에 시작하는 것(먼저 시작하는 것부터)
 *  - 해마다 열리는 것: 축제는 이번 달 · 다음 달, 스포츠는 2달 안(가까운 순). "끝남"이 없습니다.
 */
export function upcomingByGenre(festivals: Festival[], genre: FestivalGenre, today: string): Festival[] {
  const ofGenre = festivals.filter((f) => f.genre === genre);
  const month = monthOf(today);
  const yearly = ofGenre
    .filter((f) => !isDated(f))
    .filter((f) => monthsUntil(f, month) <= (f.kind === "sport" ? SPORT_WINDOW_MONTHS : 1))
    .sort((a, b) => monthsUntil(a, month) - monthsUntil(b, month));
  return [...upcomingPopups(ofGenre.filter(isDated), today), ...yearly];
}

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

/** 줄 맨 위 작은 글: 날짜가 있으면 "진행 중 · 12.3까지" / "D-4 · 12.5 시작", 축제면 "이번 달 열려요" 또는 "12월" */
export function cultureStatusText(festival: Festival, today: string): string {
  if (festival.kind === "space") return ALWAYS_OPEN_LABEL;
  if (festival.dates) return popupStatusText(festival, today);
  return cardBadge(festival, today) ?? periodLabel(festival);
}
