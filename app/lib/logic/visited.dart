// 다녀온 곳 계산. 웹 web/src/lib/visited.ts 와 같은 규칙 · 같은 저장 모양([{"id", "date"}] JSON)입니다.
// 하트(가고 싶은 곳)와 따로 "어디를 언제 다녀왔는지"를 두는 까닭: 내 캘린더에 다녀온 날을 찍으려고요.
// 저장(이 휴대폰)은 controllers/visited_controller.dart 가 하고, 여기는 화면 없이 테스트할 수 있는 순수 함수만 둡니다.
import 'dart:convert';

/// 저장할 때 쓰는 이름(웹 localStorage 와 같은 이름)
const visitedKey = 'jeju-moment:visited';

/// 다녀온 기록 한 줄: 무엇(id)을 언제(제주 날짜 "2026-12-03") 다녀왔는지
class Visit {
  const Visit(this.id, this.date);
  final String id;
  final String date;

  Map<String, String> toJson() => {'id': id, 'date': date};

  @override
  bool operator ==(Object other) => other is Visit && other.id == id && other.date == date;

  @override
  int get hashCode => Object.hash(id, date);

  @override
  String toString() => 'Visit($id, $date)';
}

final _day = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// 저장된 글 → 기록 목록. 비었거나 깨진 줄은 버립니다(화면이 죽지 않게). 같은 id 는 앞의 것만
List<Visit> parseVisited(String? raw) {
  if (raw == null || raw.isEmpty) return [];
  try {
    final value = jsonDecode(raw);
    if (value is! List) return [];
    final seen = <String>{};
    final visits = <Visit>[];
    for (final v in value) {
      if (v is! Map) continue;
      final id = v['id'];
      final date = v['date'];
      if (id is! String || date is! String || !_day.hasMatch(date) || !seen.add(id)) continue;
      visits.add(Visit(id, date));
    }
    return visits;
  } catch (_) {
    return [];
  }
}

/// 기록 목록 → 저장할 글
String encodeVisited(List<Visit> visits) => jsonEncode([for (final v in visits) v.toJson()]);

/// 다녀왔어요: 맨 앞에 기록합니다. 이미 있으면 날짜만 새로(최근에 기록한 것이 위)
List<Visit> markVisited(List<Visit> visits, String id, String date) => [
  Visit(id, date),
  for (final v in visits)
    if (v.id != id) v,
];

/// 되돌리기: 다녀온 기록에서 뺍니다.
List<Visit> unmarkVisited(List<Visit> visits, String id) => [
  for (final v in visits)
    if (v.id != id) v,
];

/// 가고 싶은 곳 = 하트 목록에서 이미 다녀온 곳을 뺀 것(두 칸에 겹쳐 보이지 않게)
List<String> wishIds(List<String> favorites, List<Visit> visits) {
  final done = {for (final v in visits) v.id};
  return [
    for (final id in favorites)
      if (!done.contains(id)) id,
  ];
}
