import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../logic/paging.dart';
import 'culture_store.dart' show LoadStatus;
import 'safe_notifier.dart';

/// 「더 보기」의 상태: 쉼 · 받는 중 · 실패
enum MoreStatus { idle, loading, error }

/// 나눠 받는 목록 하나의 상태: 첫 묶음 · 「더 보기」 · 다시 시도. 웹 hooks/usePagedList.ts 와 같은 일.
/// 조건(key)이 바뀌면 [show] 가 받은 목록과 cursor 를 버리고 처음부터 받습니다.
/// 늦게 온 앞 조건의 응답은 [_generation] 으로 알아보고 버립니다.
class PagedListController<T> extends ChangeNotifier with SafeNotifier {
  PagedListController({required this.idOf});

  /// 같은 것을 두 번 붙이지 않으려고 항목의 id 를 꺼내는 함수
  final Object Function(T) idOf;

  String? _key;
  Future<Page<T>> Function(int? cursor)? _fetch;
  int _generation = 0; // 조건이 바뀌거나 처음부터 다시 받을 때마다 1 씩 올립니다

  LoadStatus status = LoadStatus.loading;
  MoreStatus more = MoreStatus.idle;
  List<T> items = const [];
  int total = 0;
  int? nextCursor;

  /// 「더 보기」 단추를 보일지: 첫 묶음을 받았고 다음 묶음이 있을 때(next_cursor 가 null 이면 숨김)
  bool get hasMore => status == LoadStatus.ready && nextCursor != null;

  /// 이 조건(key)의 목록을 보입니다. 같은 조건이면 아무것도 하지 않고, 바뀌면 처음부터 받습니다.
  /// [fetch] 는 cursor 를 받아 그 묶음을 돌려주는 함수(처음엔 null 로 부름).
  Future<void> show(String key, Future<Page<T>> Function(int? cursor) fetch) {
    if (key == _key) return Future.value();
    _key = key;
    _fetch = fetch;
    return reload();
  }

  /// 같은 조건으로 처음부터 다시(첫 묶음 실패의 「다시 시도」 · 당겨서 새로고침)
  Future<void> reload() async {
    final fetch = _fetch;
    if (fetch == null) return;
    final generation = ++_generation;
    status = LoadStatus.loading;
    more = MoreStatus.idle;
    items = const [];
    total = 0;
    nextCursor = null;
    notifyListeners();
    try {
      final page = await fetch(null); // 처음에는 cursor 없이
      if (isDisposed || generation != _generation) return; // 그사이 조건이 바뀜
      items = page.items;
      total = page.total;
      nextCursor = page.nextCursor;
      status = LoadStatus.ready;
    } on ApiException {
      if (isDisposed || generation != _generation) return;
      status = LoadStatus.error;
    }
    notifyListeners();
  }

  /// 다음 묶음을 받아 뒤에 붙입니다. 받는 중이면 아무것도 하지 않습니다(두 번 눌러도 한 번).
  /// 실패해도 받은 목록은 그대로 두고 more 만 error 로 → 다시 부르면 같은 cursor 로 다시 받습니다.
  Future<void> loadMore() async {
    final fetch = _fetch;
    final sent = nextCursor;
    if (fetch == null || !hasMore || more == MoreStatus.loading || sent == null) return;
    final generation = _generation;
    more = MoreStatus.loading;
    notifyListeners();
    try {
      final page = await fetch(sent); // 받은 값을 그대로 보냄
      if (isDisposed || generation != _generation || nextCursor != sent) return;
      items = appendUnique(items, page.items, idOf);
      total = page.total;
      nextCursor = page.nextCursor;
      more = MoreStatus.idle;
    } on ApiException {
      if (isDisposed || generation != _generation) return;
      more = MoreStatus.error;
    }
    notifyListeners();
  }
}
