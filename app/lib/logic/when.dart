// "언제 갈까" 계산: 오늘 · 이번 주말 · 고른 날짜에 열리는지. 날짜는 모두 "2026-12-05" 글자(한국 날짜)입니다.
// 웹 web/src/lib/when.ts 와 같은 규칙 · 같은 결과를 냅니다.
import '../models/festival.dart';

/// 언제: "today" · "weekend" · "2026-12-05"(고른 날짜). null 이면 언제든.
typedef When = String?;

DateTime _utc(String day) => DateTime.utc(int.parse(day.substring(0, 4)), int.parse(day.substring(5, 7)), int.parse(day.substring(8, 10)));

String _pad(int n) => n.toString().padLeft(2, '0');

/// DateTime(UTC) → "2026-12-05"
String dayText(DateTime d) => '${d.year}-${_pad(d.month)}-${_pad(d.day)}';

/// 오늘 날짜를 제주(한국, UTC+9) 시간으로 "2026-11-30" 모양으로. 기기 시간대가 달라도 같은 날로 셉니다.
String jejuToday(DateTime now) => dayText(now.toUtc().add(const Duration(hours: 9)));

String addDays(String day, int n) => dayText(_utc(day).add(Duration(days: n)));

/// 0 = 일요일 … 6 = 토요일 (웹의 getUTCDay 와 같게)
int weekday(String day) => _utc(day).weekday % 7;

/// 두 날짜 사이 며칠: "2026-11-30" → "2026-12-01" 은 1
int daysBetween(String from, String to) => _utc(to).difference(_utc(from)).inDays;

/// 이번 주말: 토요일이면 [토, 일], 일요일이면 [일], 평일이면 다가오는 [토, 일]
List<String> weekendDays(String today) {
  final w = weekday(today);
  if (w == 0) return [today];
  final saturday = addDays(today, 6 - w);
  return [saturday, addDays(saturday, 1)];
}

/// When → 확인할 날짜들. 언제든이면 null
List<String>? daysFor(When when, String today) {
  if (when == null) return null;
  if (when == 'today') return [today];
  if (when == 'weekend') return weekendDays(today);
  return [when];
}

const _dayNames = ['일', '월', '화', '수', '목', '금', '토'];

/// "2026-12-05" → "12.5(토)"
String shortDay(String day) => '${int.parse(day.substring(5, 7))}.${int.parse(day.substring(8, 10))}(${_dayNames[weekday(day)]})';

/// 목록 제목 앞에 붙일 말: "오늘 12.2(수)" · "이번 주말 12.5(토) ~ 12.6(일)" · "12.9(수)"
String? whenLabel(When when, String today) {
  final days = daysFor(when, today);
  if (days == null) return null;
  final range = days.length == 1 ? shortDay(days.first) : '${shortDay(days.first)} ~ ${shortDay(days.last)}';
  if (when == 'today') return '오늘 $range';
  if (when == 'weekend') return '이번 주말 $range';
  return range;
}

/// 그날 열리는지.
/// 팝업 · 전시 · 공연: 기간(dates) 안이면.
/// 축제: 해마다 열리므로 공공데이터의 개최 기간(lastHeld)을 같은 해로 옮겨 "월-일"로 비교합니다(예상).
bool isOnDay(Festival festival, String day) {
  if (festival.kind == FestivalKind.space) return true; // 문화공간은 늘 열려 있음(쉬는 날은 상세의 이용 안내로)
  final dates = festival.dates;
  if (dates != null) return dates.start.compareTo(day) <= 0 && day.compareTo(dates.end) <= 0;
  final held = festival.lastHeld;
  if (held == null) return false;
  final md = day.substring(5);
  final from = held.start.substring(5);
  final to = held.end.substring(5);
  if (from.compareTo(to) <= 0) return from.compareTo(md) <= 0 && md.compareTo(to) <= 0;
  return md.compareTo(from) >= 0 || md.compareTo(to) <= 0; // 해를 넘기는 축제(12월 ~ 1월)
}
