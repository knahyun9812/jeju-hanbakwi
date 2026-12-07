// 후기 상태: 불러오기 · 오류 · 쓰기 자리(로그인 · 다녀온 곳) · 남기기 · 고치기 · 지우기 · 신고 · 서버 오류 안내
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/api/api_client.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/controllers/login_controller.dart';
import 'package:jeju_hanbakwi/controllers/paged_list_controller.dart' show MoreStatus;
import 'package:jeju_hanbakwi/controllers/reviews_controller.dart';
import 'package:jeju_hanbakwi/controllers/visited_controller.dart';
import 'package:jeju_hanbakwi/logic/reviews.dart';
import 'package:jeju_hanbakwi/logic/visited.dart';
import 'package:jeju_hanbakwi/models/review.dart';

import '../support.dart';
import 'help_ai_controller_test.dart' show FakeLoginGate;

void main() {
  late FakeApi api;
  late FakeLoginGate gate;
  late VisitedController visited;

  Future<ReviewsController> make({String? token, bool visitedHere = true, bool configured = true}) async {
    gate = FakeLoginGate(token: token, configured: configured);
    visited = VisitedController(storage: MemoryVisitedStorage([if (visitedHere) const Visit('canola', '2026-12-01')]));
    await visited.load();
    final c = ReviewsController(
      api: api,
      login: LoginController(gate),
      visited: visited,
      kind: ReviewKind.festival,
      placeId: 'canola',
    );
    await c.load();
    return c;
  }

  setUp(() => api = FakeApi()..reviews = [otherReview()]);

  test('불러오면 목록 · 감정 목록, 서버가 꺼져 있으면 error', () async {
    final c = await make();
    expect(c.status, ReviewsStatus.ready);
    expect(c.list.items.single.body, '바람이 좋아요');
    expect(c.emojiOf('calm'), '😌');

    api.failReviews = true;
    await c.load();
    expect(c.status, ReviewsStatus.error);
  });

  test('후기 0개는 오류가 아니라 빈 목록', () async {
    api.reviews = [];
    final c = await make();
    expect(c.status, ReviewsStatus.ready);
    expect(c.list.items, isEmpty);
  });

  test('목록만 503 이면 error + 서버 문구, 감정 목록은 받아 두고 쓰기는 그대로 됨', () async {
    api.reviewListError = const ApiException('후기를 잠시 불러오지 못했어요.', statusCode: 503);
    final c = await make(token: 'tok');
    expect(c.status, ReviewsStatus.error);
    expect(c.loadError, '후기를 잠시 불러오지 못했어요.');
    expect(c.options, isNotNull);

    api.reviewListError = null;
    c.setBody('좋았어요');
    expect(await c.submit(), ReviewMode.write);
    expect(c.status, ReviewsStatus.ready); // 남긴 뒤 다시 받으면 오류 안내가 사라짐
    expect(c.mine?.body, '좋았어요');
  });

  test('로그인 안 하고 남기기 → login 을 돌려주고 쓴 글은 그대로', () async {
    final c = await make();
    c.setBody('좋았어요');
    expect(await c.submit(), ReviewMode.login);
    expect(c.body, '좋았어요');
    await gate.signIn();
    await pumpEventQueue();
    expect(c.body, '좋았어요');
    expect(await c.submit(), ReviewMode.write);
    expect(c.mine?.body, '좋았어요');
  });

  test('쓰기 자리: 로그인 설정 없음 · 로그인 안 함 · 다녀온 곳 아님 · 쓰기', () async {
    expect((await make(configured: false)).mode, ReviewMode.off);
    expect((await make()).mode, ReviewMode.login);
    expect((await make(token: 'tok', visitedHere: false)).mode, ReviewMode.notVisited);
    expect((await make(token: 'tok')).mode, ReviewMode.write);
  });

  test('로그인하면 목록을 다시 받아 내 글이 보임', () async {
    api.reviews = [const Review(id: 5, body: '내 글', author: 'to**', createdAt: '')];
    final c = await make();
    expect(c.mine, isNull);
    await gate.signIn();
    await pumpEventQueue();
    expect(c.mine?.id, 5);
    expect(c.mode, ReviewMode.mine);
  });

  test('남기기 → 칸을 비우고 내 후기(mine) 로', () async {
    final c = await make(token: 'tok');
    c.setBody('  유채꽃이 곱닥했어요 ');
    c.pickEmotion('love');
    c.tapTag('곱닥하다');
    await c.submit();
    expect(c.notice, ReviewText.saved);
    expect(c.body, '');
    expect(c.mine?.body, '유채꽃이 곱닥했어요');
    expect(c.mine?.emotion, 'love');
    expect(c.mode, ReviewMode.mine);
  });

  test('다녀온 곳이 아니면 보내지 않음, 빈 글도 보내지 않음', () async {
    final c = await make(token: 'tok', visitedHere: false);
    c.setBody('좋아요');
    expect(await c.submit(), ReviewMode.notVisited);
    expect(c.notice, ReviewText.notVisited);
    expect(api.reviews.length, 1);

    final d = await make(token: 'tok');
    expect(d.submittable, isFalse);
  });

  test('고치기 · 지우기', () async {
    final c = await make(token: 'tok');
    c.setBody('처음 글');
    await c.submit();

    c.startEdit();
    expect(c.body, '처음 글');
    c.setBody('고친 글');
    await c.submit();
    expect(c.notice, ReviewText.updated);
    expect(c.mine?.body, '고친 글');
    expect(c.mine?.edited, isTrue);

    await c.deleteMine();
    expect(c.notice, ReviewText.deleted);
    expect(c.mine, isNull);
    expect(c.mode, ReviewMode.write);
  });

  test('금칙어(400)는 서버 문구, 401 이면 다시 로그인 안내', () async {
    final c = await make(token: 'tok');
    c.setBody('나쁜 말');
    api.nextWriteError = const ApiException('고운 말로 다시 써 주세요.', statusCode: 400);
    await c.submit();
    expect(c.notice, '고운 말로 다시 써 주세요.');
    expect(c.noticeIsError, isTrue);
    expect(c.body, '나쁜 말'); // 칸은 그대로 두어 고쳐 쓰게

    api.nextWriteError = const ApiException('로그인', statusCode: 401);
    await c.submit();
    expect(c.notice, ReviewText.relogin);
    expect(c.mode, ReviewMode.login);
  });

  test('신고: 로그인 안 했으면 안내만, 했으면 서버로', () async {
    final c = await make();
    await c.report(1);
    expect(c.notice, ReviewText.reportLogin);
    expect(api.reported, isEmpty);

    final d = await make(token: 'tok');
    await d.report(1);
    expect(api.reported, [1]);
    expect(d.notice, ReviewText.reported);
  });

  test('나눠 받기: 처음엔 cursor 없이, 「더 보기」로 끝까지 · 두 번 눌러도 한 번 · 실패하면 받은 글 유지', () async {
    api.reviews = [for (var i = 1; i <= 45; i++) otherReview(id: i, body: '글 $i')];
    final c = await make();
    expect(api.reviewCursors, [null]);
    expect(c.list.items, hasLength(20));
    expect(c.list.total, 45);
    expect(c.hasMore, isTrue);

    // 받는 중에 또 눌러도 요청은 하나
    final first = c.loadMore();
    final second = c.loadMore();
    expect(c.more, MoreStatus.loading);
    await Future.wait([first, second]);
    expect(api.reviewCursors, [null, 20]);
    expect(c.list.items, hasLength(40));

    // 실패: 받은 40개는 그대로, 다시 누르면 같은 cursor 로
    api.failMore = true;
    await c.loadMore();
    expect(c.more, MoreStatus.error);
    expect(c.list.items, hasLength(40));
    api.failMore = false;
    await c.loadMore();
    expect(api.reviewCursors, [null, 20, 40, 40]);
    expect(c.list.items.map((r) => r.id).toSet(), hasLength(45));
    expect(c.hasMore, isFalse); // 마지막 묶음(next_cursor null) → 단추 숨김
  });
}
