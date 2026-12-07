import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../brand.dart';
import '../logic/paging.dart';
import '../logic/reviews.dart';
import '../models/review.dart';
import 'login_controller.dart';
import 'paged_list_controller.dart' show MoreStatus;
import 'safe_notifier.dart';
import 'visited_controller.dart';

enum ReviewsStatus { loading, error, ready }

/// 한 곳(문화생활 · 특별한 제주)의 방문 후기 상태: 목록 · 감정/태그 목록 · 쓰기 칸 · 고치기 · 지우기 · 신고.
/// 계산은 logic/reviews.dart. 「다녀온 곳에만 쓰기」는 다녀온 기록이 이 기기에만 있어 여기서 막습니다(서버는 로그인만 확인).
/// 로그인하거나 로그아웃하면 목록을 다시 받아 내 글(mine)을 새로 표시합니다.
/// 목록은 20개씩 나눠 받습니다(「더 보기」 = [loadMore]). 글을 쓰거나 지우면 첫 묶음부터 다시 받습니다.
class ReviewsController extends ChangeNotifier with SafeNotifier {
  ReviewsController({
    required this.api,
    required this.login,
    required this.visited,
    required this.kind,
    required this.placeId,
  }) : _lastToken = login.token {
    login.addListener(_onLogin);
    visited.addListener(notifyListeners);
  }

  final ApiClient api;
  final LoginController login;
  final VisitedController visited;
  final ReviewKind kind;
  final String placeId;

  ReviewsStatus status = ReviewsStatus.loading;
  ReviewOptions? options;
  ReviewList list = const ReviewList();

  /// 「더 보기」 상태. 받는 중이면 다시 받지 않습니다(두 번 눌러도 한 번).
  MoreStatus more = MoreStatus.idle;
  int _generation = 0; // 첫 묶음부터 다시 받을 때마다 1 씩: 늦게 온 앞 응답을 버리려고

  /// 「더 보기」 단추를 보일지(next_cursor 가 null 이면 숨김)
  bool get hasMore => status == ReviewsStatus.ready && list.nextCursor != null;

  /// 목록을 못 받았을 때 보여 줄 서버 문구(503 이면 「잠시 불러오지 못했어요」, 꺼져 있으면 연결 안내)
  String? loadError;

  // 쓰기 칸
  bool editing = false; // 내 후기를 고치는 중
  String body = '';
  String? emotion;
  List<String> tags = const [];
  bool sending = false;

  /// 쓰기 · 지우기 · 신고 결과 안내(성공도 오류도). 화면이 한 줄로 보여 줍니다.
  String? notice;
  bool noticeIsError = false;

  /// 서버가 401 을 준 토큰. 같은 토큰이면 로그인 전처럼 보고 다시 로그인을 안내합니다.
  String? _staleToken;
  String? _lastToken;

  String? get token => login.token != null && login.token != _staleToken ? login.token : null;

  bool get isVisited => visited.dateOf(placeId) != null;
  Review? get mine => myReview(list.items);

  ReviewMode get mode =>
      reviewMode(configured: login.configured, token: token, visited: isVisited, hasMine: mine != null);

  int get maxLength => options?.maxLength ?? 300;
  int get maxTags => options?.maxTags ?? 5;
  BodyProblem? get problem => bodyProblem(body, maxLength);
  bool get submittable => !sending && problem == null;

  /// 감정 key → 이모지(목록에 없는 key 는 빈 글)
  String emojiOf(String? key) {
    for (final e in options?.emotions ?? const <EmotionOption>[]) {
      if (e.key == key) return e.emoji;
    }
    return '';
  }

  /// 목록과 감정/태그 목록을 따로 받습니다. 목록이 안 와도(DB 꺼짐 503) 쓰기 칸은 그대로 보이게,
  /// 감정/태그 목록(DB 를 안 씀)만 와도 칸을 그릴 수 있게 나눴습니다. 후기 0개는 오류가 아니라 빈 목록입니다.
  Future<void> load() async {
    status = ReviewsStatus.loading;
    loadError = null;
    notifyListeners();
    await Future.wait([_loadOptions(), _loadList()]);
    notifyListeners();
  }

  Future<void> _loadOptions() async {
    if (options != null) return;
    try {
      options = await api.getReviewOptions();
    } on ApiException {
      options = null; // 서버가 아예 꺼짐: 글 칸만 그리고, 다시 불러오기 때 또 받습니다
    }
  }

  Future<void> _loadList() async {
    final generation = ++_generation;
    more = MoreStatus.idle;
    try {
      final first = await api.getReviews(kind, placeId, token: token); // 처음에는 cursor 없이
      if (generation != _generation) return;
      list = first;
      status = ReviewsStatus.ready;
    } on ApiException catch (e) {
      if (generation != _generation) return;
      status = ReviewsStatus.error;
      loadError = e.message;
    }
  }

  /// 다음 묶음을 뒤에 붙입니다. 실패해도 받은 후기는 그대로 두고 more 만 error(다시 부르면 같은 cursor 로 다시).
  Future<void> loadMore() async {
    final sent = list.nextCursor;
    if (!hasMore || more == MoreStatus.loading || sent == null) return;
    final generation = _generation;
    more = MoreStatus.loading;
    notifyListeners();
    try {
      final next = await api.getReviews(kind, placeId, token: token, cursor: sent); // 받은 값을 그대로 보냄
      if (isDisposed || generation != _generation || list.nextCursor != sent) return;
      list = ReviewList(
        items: appendUnique(list.items, next.items, (r) => r.id),
        nextCursor: next.nextCursor,
        total: next.total,
        emotions: next.emotions,
        tags: next.tags,
      );
      more = MoreStatus.idle;
    } on ApiException {
      if (isDisposed || generation != _generation) return;
      more = MoreStatus.error;
    }
    notifyListeners();
  }

  /// 목록만 다시(쓰기 · 지우기 · 로그인 뒤). 아까 못 받았어도 이번에 받으면 오류 안내가 사라집니다.
  Future<void> _refresh() async {
    await _loadList();
    notifyListeners();
  }

  void _onLogin() {
    if (login.token == _lastToken) return notifyListeners();
    _lastToken = login.token;
    // 쓰던 글은 그대로 둡니다(로그인하러 갔다 와서 바로 「남기기」를 누르게)
    notice = null;
    if (status != ReviewsStatus.loading) {
      _refresh();
    } else {
      notifyListeners();
    }
  }

  Future<void> signIn() => login.signIn();
  Future<void> signOut() => login.signOut();

  void setBody(String text) {
    body = text;
    notifyListeners();
  }

  /// 같은 감정을 다시 누르면 고른 것을 풉니다(고르지 않아도 됨).
  void pickEmotion(String key) {
    emotion = emotion == key ? null : key;
    notifyListeners();
  }

  void tapTag(String word) {
    tags = toggleTag(tags, word, maxTags);
    notifyListeners();
  }

  /// 내 후기 고치기: 지금 내용을 칸에 채웁니다.
  void startEdit() {
    final r = mine;
    if (r == null) return;
    editing = true;
    body = r.body;
    emotion = r.emotion;
    tags = [...r.tags];
    notice = null;
    notifyListeners();
  }

  void cancelEdit() {
    editing = false;
    _clearDraft();
    notifyListeners();
  }

  void _clearDraft() {
    body = '';
    emotion = null;
    tags = const [];
  }

  /// 남기기(새 글) 또는 저장(고치기). 성공하면 칸을 비우고 목록을 다시 받습니다.
  /// 보내지 못하는 까닭을 돌려줍니다: login 이면 화면이 「로그인해야 해요」 창을 띄우고, off · notVisited 는 안내 한 줄.
  Future<ReviewMode> submit() async {
    final gate = editing ? ReviewMode.write : mode;
    if (gate == ReviewMode.off) _say(ReviewText.off, error: true);
    if (gate == ReviewMode.notVisited) _say(ReviewText.notVisited, error: true);
    if (gate != ReviewMode.write) {
      notifyListeners();
      return gate;
    }
    final t = token;
    if (t == null || !submittable) return gate;
    final mineNow = mine;
    // 다시 그리기 전에 두 번 눌러도 한 번만 보내게 await 전에 잠급니다.
    sending = true;
    notice = null;
    notifyListeners();
    try {
      if (editing && mineNow != null) {
        await api.updateReview(mineNow.id, token: t, body: body.trim(), emotion: emotion, tags: tags);
        _say(ReviewText.updated);
      } else {
        await api.createReview(kind, placeId, token: t, body: body.trim(), emotion: emotion, tags: tags);
        _say(ReviewText.saved);
      }
      editing = false;
      _clearDraft();
      await _refresh();
    } on ApiException catch (e) {
      _fail(e, t);
      // 이미 썼다면(409) 목록을 다시 받아 내 후기를 보여 줍니다(다른 기기에서 쓴 경우).
      if (e.statusCode == 409) await _refresh();
    } finally {
      sending = false;
      notifyListeners();
    }
    return gate;
  }

  Future<void> deleteMine() async {
    final t = token;
    final r = mine;
    if (t == null || r == null) return;
    sending = true;
    notifyListeners();
    try {
      await api.deleteReview(r.id, token: t);
      editing = false;
      _clearDraft();
      _say(ReviewText.deleted);
      await _refresh();
    } on ApiException catch (e) {
      _fail(e, t);
    } finally {
      sending = false;
      notifyListeners();
    }
  }

  /// 신고. 로그인 안 했으면 안내만. 숨겨졌으면 목록에서 바로 뺍니다.
  Future<void> report(int id) async {
    final t = token;
    if (t == null) {
      _say(ReviewText.reportLogin, error: true);
      notifyListeners();
      return;
    }
    try {
      final hidden = await api.reportReview(id, token: t);
      _say(hidden ? ReviewText.hidden : ReviewText.reported);
      if (hidden) await _refresh();
    } on ApiException catch (e) {
      _fail(e, t);
    }
    notifyListeners();
  }

  void _say(String text, {bool error = false}) {
    notice = text;
    noticeIsError = error;
  }

  void _fail(ApiException e, String usedToken) {
    if (e.isUnauthorized) _staleToken = usedToken;
    _say(reviewErrorText(e.statusCode, e.message), error: true);
  }

  @override
  void dispose() {
    login.removeListener(_onLogin);
    visited.removeListener(notifyListeners);
    super.dispose();
  }
}
