// 홈 지도 아래 "분야별로 보기"(전시 · 팝업 · 축제 · 공연 · 스포츠 다섯 버튼)에 쓰는 계산.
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

/// 그 분야에서 홈에 먼저 보여 줄 것들.
///  - 팝업 · 전시 · 공연: 지금 열려 있는 것 → 한 달 안에 시작하는 것
///  - 축제: 이번 달 · 다음 달에 열리는 축제(가까운 순)
///  - 스포츠: 2달 안에 열리는 것만
List<Festival> upcomingByKind(List<Festival> festivals, FestivalKind kind, String today) {
  final ofKind = festivals.where((f) => f.kind == kind).toList();
  if (kind != FestivalKind.festival && kind != FestivalKind.sport) return upcomingDated(ofKind, today);
  final month = monthOf(today);
  final within = kind == FestivalKind.sport ? sportWindowMonths : 1;
  final picked = ofKind.where((f) => monthsUntil(f, month) <= within).toList();
  // 가까운 순. 같은 달이면 원래 순서를 지킵니다.
  final order = {for (var i = 0; i < picked.length; i++) picked[i].id: i};
  picked.sort((a, b) {
    final diff = monthsUntil(a, month) - monthsUntil(b, month);
    return diff != 0 ? diff : order[a.id]! - order[b.id]!;
  });
  return picked;
}

/// 분야별 개수(끝난 것 · 먼 스포츠는 빼고). 버튼 아래 숫자와 "전체 보기 n곳"에 씁니다.
Map<FestivalKind, int> countByKind(List<Festival> festivals, String today) {
  final counts = {for (final kind in FestivalKind.values) kind: 0};
  for (final f in festivals) {
    if (!isEnded(f, today) && isShownNow(f, today)) counts[f.kind] = counts[f.kind]! + 1;
  }
  return counts;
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
  if (f.dates != null) return datedStatusText(f, today);
  return cardBadge(f, today) ?? periodLabel(f);
}
