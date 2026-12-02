// 홈 지도 아래 "분야별로 보기"(전시 · 팝업 · 축제 · 공연 · 스포츠 다섯 버튼)에 쓰는 계산.
// 화면 없이 테스트하려고 컴포넌트와 떼어 둡니다.
import { cardBadge, isEnded, isShownNow, monthOf, monthsUntil, periodLabel, SPORT_WINDOW_MONTHS, type Festival, type FestivalKind } from "./festivals";
import { popupStatusText, upcomingPopups } from "./popups";

/**
 * 그 분야에서 홈에 먼저 보여 줄 것들.
 *  - 팝업 · 전시 · 공연: 지금 열려 있는 것(곧 끝나는 것부터) → 한 달 안에 시작하는 것(먼저 시작하는 것부터)
 *  - 축제: 이번 달 · 다음 달에 열리는 축제(가까운 순). 해마다 열려서 "끝남"이 없습니다.
 *  - 스포츠: 축제처럼 해마다 열리고, 2달 안에 열리는 것만.
 */
export function upcomingByKind(festivals: Festival[], kind: FestivalKind, today: string): Festival[] {
  const ofKind = festivals.filter((f) => f.kind === kind);
  if (kind !== "festival" && kind !== "sport") return upcomingPopups(ofKind, today);
  const month = monthOf(today);
  const within = kind === "sport" ? SPORT_WINDOW_MONTHS : 1; // 축제는 이번 달 · 다음 달, 스포츠는 2달 안
  return ofKind.filter((f) => monthsUntil(f, month) <= within).sort((a, b) => monthsUntil(a, month) - monthsUntil(b, month));
}

/** 분야 전체 개수(끝난 것은 빼고). 버튼 옆 숫자와 "전체 보기 n곳"에 씁니다. */
export function countByKind(festivals: Festival[], today: string): Record<FestivalKind, number> {
  const counts: Record<FestivalKind, number> = { festival: 0, popup: 0, exhibition: 0, performance: 0, sport: 0 };
  for (const f of festivals) if (!isEnded(f, today) && isShownNow(f, today)) counts[f.kind] += 1;
  return counts;
}

/** 줄 맨 위 작은 글: 날짜가 있으면 "진행 중 · 12.3까지" / "D-4 · 12.5 시작", 축제면 "이번 달 열려요" 또는 "12월" */
export function cultureStatusText(festival: Festival, today: string): string {
  if (festival.dates) return popupStatusText(festival, today);
  return cardBadge(festival, today) ?? periodLabel(festival);
}
