// 방문 후기 계산: 쓰기 자리 고르기 · 글 길이 · 태그 고르기 · 모은 수 순서 · 날짜 · 오류 안내
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/logic/reviews.dart';
import 'package:jeju_hanbakwi/models/review.dart';

import '../support.dart';

void main() {
  group('reviewMode', () {
    ReviewMode mode({bool configured = true, String? token = 'tok', bool visited = true, bool hasMine = false}) =>
        reviewMode(configured: configured, token: token, visited: visited, hasMine: hasMine);

    test('로그인 설정이 없으면 off, 로그인 안 했으면 login', () {
      expect(mode(configured: false), ReviewMode.off);
      expect(mode(token: null), ReviewMode.login);
    });

    test('다녀온 곳이 아니면 notVisited, 다녀왔으면 write', () {
      expect(mode(visited: false), ReviewMode.notVisited);
      expect(mode(), ReviewMode.write);
    });

    test('내 글이 있으면 다녀온 기록이 없어도 mine(고치고 지울 수 있게)', () {
      expect(mode(visited: false, hasMine: true), ReviewMode.mine);
    });
  });

  test('bodyProblem: 앞뒤 빈칸을 빼고 1 ~ 최대 글자', () {
    expect(bodyProblem('   ', 300), BodyProblem.empty);
    expect(bodyProblem(' 좋아요 ', 300), isNull);
    expect(bodyProblem('가' * 300, 300), isNull);
    expect(bodyProblem('가' * 301, 300), BodyProblem.long);
    // 이모지는 한 글자로 셉니다
    expect(bodyProblem('😍' * 3, 3), isNull);
  });

  test('toggleTag: 누르면 더하고 다시 누르면 빼며, 최대 수를 넘지 않음', () {
    expect(toggleTag([], '지꺼지다', 2), ['지꺼지다']);
    expect(toggleTag(['지꺼지다'], '지꺼지다', 2), isEmpty);
    expect(toggleTag(['a', 'b'], 'c', 2), ['a', 'b']);
    expect(toggleTag(['a', 'b'], 'a', 2), ['b']);
  });

  test('countsInOrder: 많은 순, 같으면 목록 순, 0 과 모르는 것은 뺌', () {
    expect(countsInOrder({'calm': 2, 'love': 2, 'joy': 3, 'wow': 0, 'x': 9}, ['love', 'joy', 'wow', 'calm']), [
      ('joy', 3),
      ('love', 2),
      ('calm', 2),
    ]);
  });

  test('myReview: mine 인 후기를 찾음', () {
    expect(myReview([otherReview()]), isNull);
    const mine = Review(id: 9, body: '내 글', author: 'to**', createdAt: '', mine: true);
    expect(myReview([otherReview(), mine])?.id, 9);
  });

  test('reviewDay: 제주 날짜로 (UTC 저녁이면 다음 날)', () {
    expect(reviewDay('2026-12-07T03:00:00+00:00'), '2026.12.07');
    expect(reviewDay('2026-12-07T16:00:00+00:00'), '2026.12.08');
    expect(reviewDay('모름'), '');
  });

  test('reviewErrorText: 상태 코드마다 안내, 400 · 연결 실패는 서버 문구 그대로', () {
    expect(reviewErrorText(409, 'x'), ReviewText.already);
    expect(reviewErrorText(401, 'x'), ReviewText.relogin);
    expect(reviewErrorText(422, 'x'), ReviewText.invalid);
    expect(reviewErrorText(404, 'x'), ReviewText.gone);
    expect(reviewErrorText(400, '고운 말로 다시 써 주세요.'), '고운 말로 다시 써 주세요.');
    expect(reviewErrorText(null, '서버에 연결할 수 없어요.'), '서버에 연결할 수 없어요.');
  });
}
