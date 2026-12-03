// 내 캘린더 계산(웹 web/src/lib/calendar.ts 와 같은 규칙): 달의 칸 만들기, 날짜별로 그날의 곳 모으기, 행사 기간 띠의 줄 나누기.
// 날짜는 모두 "2026-12-05" 글자(제주 날짜), 달은 "2026-12" 글자입니다. 화면 없이 테스트할 수 있게 순수 함수만 둡니다.
// 캘린더에 찍는 것 세 가지: 가고 싶은 곳에 담은 행사의 기간(띠) · 내가 정한 갈 날 · 다녀온 날.
import '../models/festival.dart' show DateRange;
import 'visited.dart';
import 'when.dart';

/// 캘린더에 올릴 곳: 이름과(행사면) 기간
class CalendarPlace {
  const CalendarPlace(this.id, this.name, [this.dates]);
  final String id;
  final String name;
  final DateRange? dates;
}

class CalendarInput {
  const CalendarInput({required this.places, required this.wish, required this.plans, required this.visits});

  /// 이름을 찾을 곳들(담은 행사 + 특별한 제주)
  final List<CalendarPlace> places;

  /// 가고 싶은 곳 id(하트 − 다녀온 곳). 기간 띠와 갈 날은 여기 있는 곳만
  final List<String> wish;
  final Map<String, String> plans;
  final List<Visit> visits;
}

/// 그날 칸에 보이는 것: 다녀온 날 · 갈 날 · 행사 기간
enum DayItemType { visit, plan, period }

class DayItem {
  const DayItem(this.id, this.name, this.type);
  final String id;
  final String name;
  final DayItemType type;

  @override
  bool operator ==(Object other) => other is DayItem && other.id == id && other.name == name && other.type == type;

  @override
  int get hashCode => Object.hash(id, name, type);

  @override
  String toString() => 'DayItem($id, $name, ${type.name})';
}

/// "2026-12-05" → "2026-12"
String monthOf(String day) => day.substring(0, 7);

/// 달 옮기기: ("2026-12", 1) → "2027-01"
String shiftMonth(String month, int n) {
  final index = int.parse(month.substring(0, 4)) * 12 + int.parse(month.substring(5, 7)) - 1 + n;
  return '${index ~/ 12}-${(index % 12 + 1).toString().padLeft(2, '0')}';
}

/// 그 달의 마지막 날
String _lastDay(String month) => addDays('${shiftMonth(month, 1)}-01', -1);

/// 달의 칸: 일요일부터 시작하는 주(7칸)들. 그 달이 아닌 칸은 null
List<List<String?>> monthGrid(String month) {
  final first = '$month-01';
  final count = int.parse(_lastDay(month).substring(8, 10));
  final cells = <String?>[
    for (var i = 0; i < weekday(first); i++) null,
    for (var d = 0; d < count; d++) addDays(first, d),
  ];
  while (cells.length % 7 != 0) {
    cells.add(null);
  }
  return [for (var i = 0; i < cells.length; i += 7) cells.sublist(i, i + 7)];
}

/// 그날의 곳들: 다녀온 날 → 갈 날 → 행사 기간 순. 이름을 모르는 곳(끝나서 빠진 곳)은 뺍니다.
List<DayItem> dayItems(String day, CalendarInput input) {
  final byId = {for (final p in input.places) p.id: p};
  final wish = input.wish.toSet();
  final items = <DayItem>[];
  void add(String id, DayItemType type) {
    final place = byId[id];
    if (place != null) items.add(DayItem(id, place.name, type));
  }

  for (final v in input.visits) {
    if (v.date == day) add(v.id, DayItemType.visit);
  }
  for (final id in input.wish) {
    if (input.plans[id] == day) add(id, DayItemType.plan);
  }
  for (final p in input.places) {
    final dates = p.dates;
    if (wish.contains(p.id) && dates != null && dates.start.compareTo(day) <= 0 && day.compareTo(dates.end) <= 0) {
      add(p.id, DayItemType.period);
    }
  }
  return items;
}

/// 기간 띠 하나: 몇째 줄(lane)에 그릴지까지
class PeriodBand {
  const PeriodBand(this.id, this.name, this.start, this.end, this.lane);
  final String id;
  final String name;
  final String start;
  final String end;
  final int lane;

  @override
  bool operator ==(Object other) =>
      other is PeriodBand &&
      other.id == id &&
      other.name == name &&
      other.start == start &&
      other.end == end &&
      other.lane == lane;

  @override
  int get hashCode => Object.hash(id, name, start, end, lane);

  @override
  String toString() => 'PeriodBand($id, $start ~ $end, $lane)';
}

/// from ~ to(달력의 한 주)에 걸친 행사 기간 띠. 일찍 시작하는 것부터 비어 있는 가장 위 줄에 놓아
/// 여러 날에 걸친 띠가 칸마다 같은 높이로 이어지게 합니다.
/// 주마다 따로 나누는 까닭: 달 전체로 나누면 앞 주의 띠가 끝난 뒤에도 아래 줄에 밀린 띠가 "+n" 으로 숨어 버려서요.
List<PeriodBand> periodBands(String from, String to, CalendarInput input) {
  final first = from;
  final last = to;
  final wish = input.wish.toSet();
  final periods =
      [
        for (final p in input.places)
          if (wish.contains(p.id) &&
              p.dates != null &&
              p.dates!.start.compareTo(last) <= 0 &&
              first.compareTo(p.dates!.end) <= 0)
            p,
      ]..sort((a, b) {
        final byStart = a.dates!.start.compareTo(b.dates!.start);
        return byStart != 0 ? byStart : a.dates!.end.compareTo(b.dates!.end);
      });
  final laneEnds = <String>[]; // 줄마다 마지막 띠가 끝나는 날
  return [for (final p in periods) _place(p, laneEnds)];
}

PeriodBand _place(CalendarPlace p, List<String> laneEnds) {
  final dates = p.dates!;
  var lane = laneEnds.indexWhere((end) => end.compareTo(dates.start) < 0);
  if (lane == -1) {
    lane = laneEnds.length;
    laneEnds.add(dates.end);
  } else {
    laneEnds[lane] = dates.end;
  }
  return PeriodBand(p.id, p.name, dates.start, dates.end, lane);
}
