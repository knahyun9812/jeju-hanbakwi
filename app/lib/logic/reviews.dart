// 방문 후기 계산(화면 없이 테스트하는 순수 함수). 상태는 controllers/reviews_controller.dart, 그리기는 widgets/review_section.dart.
import '../brand.dart';
import '../models/review.dart';
import 'when.dart' show jejuToday;

/// 「후기 남기기」를 눌렀을 때 무엇을 할지. 쓰기 칸은 누구에게나 보이고(사용자 요청), 막는 것은 누를 때 안내합니다.
/// (내 후기가 이미 있으면 쓰기 칸 대신 내 후기 카드의 수정 · 삭제)
enum ReviewMode {
  /// 로그인 설정(env.json)이 없어 쓰기를 끔. 읽기는 됨
  off,

  /// 로그인 안 함
  login,

  /// 내 후기가 이미 있음 → 수정 · 삭제
  mine,

  /// 로그인했지만 이 기기에서 「다녀온 곳」으로 기록하지 않음
  notVisited,

  /// 쓰기 칸
  write,
}

/// 누를 때 할 일 고르기. 내 글은 다녀온 기록이 지워졌어도(다른 기기 등) 고치고 지울 수 있게 다녀온 곳 확인보다 먼저 봅니다.
ReviewMode reviewMode({
  required bool configured,
  required String? token,
  required bool visited,
  required bool hasMine,
}) {
  if (!configured) return ReviewMode.off;
  if (token == null) return ReviewMode.login;
  if (hasMine) return ReviewMode.mine;
  if (!visited) return ReviewMode.notVisited;
  return ReviewMode.write;
}

enum BodyProblem { empty, long }

/// 서버와 같은 규칙: 앞뒤 빈칸을 뺀 1 ~ maxLength 자
BodyProblem? bodyProblem(String body, int maxLength) {
  final n = body.trim().runes.length;
  if (n == 0) return BodyProblem.empty;
  if (n > maxLength) return BodyProblem.long;
  return null;
}

/// 태그 누르기: 있으면 빼고, 없으면 더합니다. 이미 [maxTags] 개면 더하지 않습니다.
List<String> toggleTag(List<String> tags, String word, int maxTags) {
  if (tags.contains(word)) {
    return [
      for (final t in tags)
        if (t != word) t,
    ];
  }
  if (tags.length >= maxTags) return tags;
  return [...tags, word];
}

/// 모아 센 수 → 많은 순(같으면 서버 목록 순서). 0 이나 목록에 없는 것은 뺍니다.
List<(String, int)> countsInOrder(Map<String, int> counts, List<String> order) {
  final rows = [
    for (final key in order)
      if ((counts[key] ?? 0) > 0) (key, counts[key]!),
  ];
  // 같은 수는 목록 순서를 지키도록 안정 정렬(index 를 함께 비교)
  final index = {for (var i = 0; i < order.length; i++) order[i]: i};
  rows.sort((a, b) => b.$2 != a.$2 ? b.$2.compareTo(a.$2) : index[a.$1]!.compareTo(index[b.$1]!));
  return rows;
}

/// 내 후기(서버는 한 곳에 한 사람 하나만 받음)
Review? myReview(List<Review> items) {
  for (final r in items) {
    if (r.mine) return r;
  }
  return null;
}

/// 쓴 날을 제주 날짜로 「2026.12.07」. 모양이 틀리면 빈 글
String reviewDay(String createdAt) {
  final t = DateTime.tryParse(createdAt);
  if (t == null) return '';
  return jejuToday(t).replaceAll('-', '.');
}

/// 서버 오류 → 화면 안내. [status] 가 null 이면 서버에 닿지 못한 것이라 서버 문구(연결 안내)를 그대로 씁니다.
/// 400(금칙어 · 내 글 신고)도 서버가 준 한국어 문구를 그대로 보여 줍니다.
String reviewErrorText(int? status, String message) => switch (status) {
  401 => ReviewText.relogin,
  404 => ReviewText.gone,
  409 => ReviewText.already,
  422 => ReviewText.invalid,
  _ => message,
};
