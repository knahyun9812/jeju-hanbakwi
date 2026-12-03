// 오일장 장날 계산. 날짜는 모두 "2026-12-03" 글자(제주 날짜)입니다. 웹 web/src/lib/marketDay.ts 와 같은 규칙.
// 서버도 next_market_day 를 주지만, 화면을 켜 둔 채 자정을 넘기면 낡으므로 오늘 날짜로 다시 셉니다.
import 'when.dart';

/// 그 날이 장날인지: 날짜 끝자리(0 은 10)가 장날 끝자리 목록에 있으면 장날. 31일은 1 · 6 장만 섭니다.
bool isMarketDay(String day, List<int> marketDays) {
  final date = int.parse(day.substring(8, 10));
  return marketDays.contains(date % 10 == 0 ? 10 : date % 10);
}

/// 오늘부터 센 다음 장날(오늘이 장날이면 오늘). 목록이 비었으면 null.
/// 끝자리 장은 길어도 열하루 안에 한 번 섭니다(31일 다음 1일로 건너뛰는 경우 포함).
String? nextMarketDay(String today, List<int> marketDays) {
  if (marketDays.isEmpty) return null;
  for (var n = 0; n < 11; n++) {
    final day = addDays(today, n);
    if (isMarketDay(day, marketDays)) return day;
  }
  return null;
}

/// [2, 7] → "2 · 7일"
String marketDaysText(List<int> marketDays) => '${marketDays.join(' · ')}일';

/// 카드 · 상세에 쓰는 한 줄: "오늘 열려요" / "다음 장 12월 9일"
String marketDayLabel(String? next, String today) {
  if (next == null) return '';
  if (next == today) return '오늘 열려요';
  return '다음 장 ${int.parse(next.substring(5, 7))}월 ${int.parse(next.substring(8, 10))}일';
}
