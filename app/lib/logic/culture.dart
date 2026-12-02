// 홈 지도 아래 "분야별로 보기"(전시·예술 ~ 팝업 아홉 칸)에 쓰는 계산.
// 웹 web/src/lib/culture.ts · popups.ts 를 한 파일로 옮겼습니다.
import '../models/festival.dart';
import 'festivals.dart';
import 'when.dart';

/// 지금 열려 있거나 [withinDays] 일 안에 시작하는 것(팝업 · 전시 · 공연)만 고릅니다.
/// 순서: 열려 있는 것(곧 끝나는 것부터) → 곧 열릴 것(먼저 시작하는 것부터).
List<Festival> upcomingDated(List<Festival> festivals, String today, {int withinDays = 31}) {
  final open = festivals.where((f) => isOpenToday(f, today)).toList()
    ..sort((a, b) => a.dates!.end.compareTo(b.dates!.end));
  final soon = festivals.where((f) {
    final dates = f.dates;
    if (dates == null || dates.start.compareTo(today) <= 0) return false;
    return daysBetween(today, dates.start) <= withinDays;
  }).toList()
    ..sort((a, b) => a.dates!.start.compareTo(b.dates!.start));
  return [...open, ...soon];
}

/// 그 칸에서 홈에 먼저 보여 줄 것들. 한 칸에 날짜가 정해진 행사와 해마다 열리는 행사가 섞일 수 있어
/// (전통·역사 = 전시 + 축제) 날짜가 정해진 것을 먼저, 해마다 열리는 것을 뒤에 둡니다.
///  - 날짜가 정해진 것: 지금 열려 있는 것 → 한 달 안에 시작하는 것
///  - 해마다 열리는 것: 축제는 이번 달 · 다음 달, 스포츠는 2달 안(가까운 순)
List<Festival> upcomingByGenre(List<Festival> festivals, FestivalGenre genre, String today) {
  final ofGenre = festivals.where((f) => f.genre == genre).toList();
  final month = monthOf(today);
  final yearly = ofGenre
      .where((f) => !isDated(f))
      .where((f) => monthsUntil(f, month) <= (f.kind == FestivalKind.sport ? sportWindowMonths : 1))
      .toList();
  // 가까운 순. 같은 달이면 원래 순서를 지킵니다.
  final order = {for (var i = 0; i < yearly.length; i++) yearly[i].id: i};
  yearly.sort((a, b) {
    final diff = monthsUntil(a, month) - monthsUntil(b, month);
    return diff != 0 ? diff : order[a.id]! - order[b.id]!;
  });
  return [...upcomingDated(ofGenre.where(isDated).toList(), today), ...yearly];
}

/// 칸마다 개수(끝난 것 · 먼 스포츠는 빼고). 버튼 아래 숫자와 "전체 보기 n곳"에 씁니다.
Map<FestivalGenre, int> countByGenre(List<Festival> festivals, String today) {
  final counts = {for (final genre in FestivalGenre.values) genre: 0};
  for (final f in festivals) {
    if (!isEnded(f, today) && isShownNow(f, today)) counts[f.genre] = counts[f.genre]! + 1;
  }
  return counts;
}

/// 지도 범례의 핀 모양별 개수: 해마다 열리는 것(동그라미) · 날짜가 정해진 것(둥근 네모). 끝난 것은 뺍니다.
({int yearly, int dated}) countPinShapes(List<Festival> festivals, String today) {
  final shown =
      festivals.where((f) => f.kind != FestivalKind.space && !isEnded(f, today) && isShownNow(f, today)).toList();
  final dated = shown.where(isDated).length;
  return (yearly: shown.length - dated, dated: dated);
}

/// 날짜가 정해진 행사의 상태 글: "진행 중 · 1.4까지" / "오늘 마지막 날" / "D-1 · 12.1 시작"
String datedStatusText(Festival f, String today) {
  final dates = f.dates;
  if (dates == null) return '';
  if (isOpenToday(f, today)) {
    if (dates.end == today) return '오늘 마지막 날';
    return '진행 중 · ${shortDate(dates.end)}까지';
  }
  return 'D-${daysBetween(today, dates.start)} · ${shortDate(dates.start)} 시작';
}

/// 줄 맨 위 작은 글: 날짜가 있으면 "진행 중 · 12.3까지" / "D-4 · 12.5 시작", 축제면 "이번 달 열려요" 또는 "12월"
String cultureStatusText(Festival f, String today) {
  if (isAlwaysOpen(f)) return alwaysOpenLabel;
  if (f.dates != null) return datedStatusText(f, today);
  return cardBadge(f, today) ?? periodLabel(f);
}
