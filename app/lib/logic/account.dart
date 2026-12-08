import 'dart:math' as math;

/// 홈 표지에 보일 로그인한 사람 이름. 화면을 남이 볼 수도 있어 이메일 전체가 아니라
/// 서버의 후기 작성자 이름(api services/reviews.py author_name) · 웹 lib/account.ts 와 같은 「앞 두 글자 + **」만 보입니다.
String maskedName(String? email) {
  final name = (email ?? '').split('@').first;
  final head = name.substring(0, math.min(2, name.length));
  return '${head.isEmpty ? '익명' : head}**';
}
