// 목록을 나눠 받기(docs/api.md 「목록을 나눠 받기」)의 계산. 웹 lib/paging.ts 와 같은 규칙입니다.
// - 처음 요청에는 cursor 를 보내지 않고, 다음부터는 서버가 준 next_cursor 를 뜻을 풀지 않고 그대로 보냅니다.
// - 같은 id 가 두 번 와도 한 번만 붙입니다.

/// 한 묶음의 개수(서버는 1~50)
const pageSize = 20;

/// 서버의 한 묶음
class Page<T> {
  const Page({
    required this.items,
    required this.nextCursor,
    required this.total,
  });

  final List<T> items;

  /// 다음 묶음 표시. null 이면 마지막 묶음 → 「더 보기」를 숨깁니다.
  final int? nextCursor;
  final int total;

  /// `{items, next_cursor, total}` → Page. 항목 하나를 바꾸는 함수를 받습니다(모르는 칸이면 null 을 돌려 건너뜀).
  static Page<T> fromJson<T>(
    Map<String, dynamic> json,
    T? Function(Map<String, dynamic>) item,
  ) => Page(
    items: [
      for (final raw in json['items'] as List? ?? const [])
        if (item(raw as Map<String, dynamic>) case final value?) value,
    ],
    nextCursor: (json['next_cursor'] as num?)?.toInt(),
    total: (json['total'] as num?)?.toInt() ?? 0,
  );
}

/// 조건 + cursor + size → "?genre=art&size=20". 빈 값(null · 빈 글자 · false)은 빼고, cursor 가 null(처음)이면 보내지 않습니다.
String pageQuery(Map<String, Object?> params, {int? cursor, int? size}) {
  final query = <String, String>{};
  for (final MapEntry(:key, :value) in params.entries) {
    final text = value is String ? value.trim() : value;
    if (text == null || text == '' || text == false) continue;
    query[key] = '$text';
  }
  if (cursor != null) query['cursor'] = '$cursor';
  if (size != null) query['size'] = '$size';
  return query.isEmpty ? '' : '?${Uri(queryParameters: query).query}';
}

/// 뒤에 붙이되, 이미 있는 id 는 한 번만 둡니다.
List<T> appendUnique<T>(List<T> items, List<T> more, Object Function(T) idOf) {
  final seen = {for (final item in items) idOf(item)};
  return [...items, ...more.where((item) => seen.add(idOf(item)))];
}
