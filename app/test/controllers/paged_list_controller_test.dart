// 나눠 받는 목록의 상태: 처음엔 cursor 없이 · 끝까지 개수 · null 이면 단추 숨김 · 조건이 바뀌면 처음부터 ·
// 같은 조건을 이어 붙임 · 두 번 눌러도 한 번 · 불러오는 중 · 0건 · 오류
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/controllers/culture_store.dart' show LoadStatus;
import 'package:jeju_hanbakwi/controllers/paged_list_controller.dart';
import 'package:jeju_hanbakwi/logic/paging.dart';
import 'package:jeju_hanbakwi/models/local_place.dart';

import '../support.dart';

void main() {
  const efforts = ['가볍게', '보통', '땀 좀 나요'];
  // 오름 45곳(걷기 부담이 돌아가며) + 오일장 1곳
  final places = [
    for (var i = 0; i < 45; i++)
      local(
        'o$i',
        'oreum',
        oreum: {'relative_m': 50, 'altitude_m': 300, 'effort': efforts[i % 3], 'parking': null, 'toilet': null},
      ),
    local('m1', 'market', marketDays: [2, 7]),
  ];

  late FakeApi api;
  late PagedListController<LocalPlace> list;

  Future<void> showOreum({String? filter}) => list.show(
    'oreum&$filter',
    (cursor) => api.getLocalPage(section: LocalSection.oreum, filter: filter, cursor: cursor),
  );

  setUp(() {
    api = FakeApi(locals: places);
    list = PagedListController<LocalPlace>(idOf: (p) => p.id);
  });

  test('처음엔 cursor 없이 → 끝까지 넘기면 개수가 맞고 마지막엔 단추를 숨긴다', () async {
    await showOreum();
    expect(api.pageRequests, ['section=oreum&filter=']);
    expect(list.items, hasLength(20));
    expect(list.total, 45);
    expect(list.hasMore, isTrue);
    while (list.hasMore) {
      await list.loadMore();
    }
    expect(api.pageRequests, [
      'section=oreum&filter=',
      'section=oreum&filter=&cursor=20',
      'section=oreum&filter=&cursor=40',
    ]);
    expect(list.items.map((p) => p.id).toSet(), hasLength(45));
    expect(list.nextCursor, isNull);
  });

  test('거르개는 이어지는 요청에도 그대로 붙고, 바꾸면 목록 · cursor 를 버리고 처음부터', () async {
    await showOreum();
    await list.loadMore();
    expect(list.items, hasLength(40));

    await showOreum(filter: '보통');
    expect(list.items, hasLength(15)); // 받은 40개는 버림
    expect(list.total, 15);
    expect(list.hasMore, isFalse);
    expect(api.pageRequests.last, 'section=oreum&filter=보통'); // 처음부터(cursor 없이)
    expect(list.items.every((p) => p.oreum!.effort == '보통'), isTrue);

    await showOreum(filter: '보통'); // 같은 조건이면 다시 받지 않음
    expect(api.pageRequests, hasLength(3));

    // 20개가 넘는 거르개: 다음 묶음에도 같은 거르개
    api.locals = [...places, ...places.map((p) => local('${p.id}x', 'oreum', oreum: {'effort': '보통'}))];
    await showOreum(filter: '땀 좀 나요');
    await showOreum(filter: '보통');
    await list.loadMore();
    expect(api.pageRequests.last, 'section=oreum&filter=보통&cursor=20');
  });

  test('받는 중에 두 번 눌러도 한 번만 받고, 같은 묶음이 두 번 붙지 않는다', () async {
    await showOreum();
    final a = list.loadMore();
    final b = list.loadMore();
    expect(list.more, MoreStatus.loading);
    await Future.wait([a, b]);
    expect(api.pageRequests.where((r) => r.contains('cursor=20')), hasLength(1));
    expect(list.items.map((p) => p.id).toSet(), hasLength(40));
  });

  test('조건이 바뀐 뒤 늦게 온 앞 조건의 응답은 버린다', () async {
    final slow = Completer<Page<LocalPlace>>();
    final waiting = list.show('slow', (_) => slow.future);
    await showOreum(filter: '보통');
    slow.complete(Page(items: places.take(3).toList(), nextCursor: 3, total: 99));
    await waiting;
    expect(list.total, 15);
    expect(list.items.every((p) => p.oreum!.effort == '보통'), isTrue);
  });

  test('불러오는 중 · 결과 0건 · 첫 묶음 오류 · 더 보기 오류', () async {
    final pending = showOreum(filter: '가볍게');
    expect(list.status, LoadStatus.loading);
    await pending;
    expect(list.status, LoadStatus.ready);

    // 결과 0건: 오류가 아니라 빈 목록, 단추 없음
    await list.show('none', (_) async => const Page<LocalPlace>(items: [], nextCursor: null, total: 0));
    expect(list.status, LoadStatus.ready);
    expect(list.items, isEmpty);
    expect(list.hasMore, isFalse);

    // 첫 묶음 오류 → reload 로 다시
    api.failLocals = true;
    await showOreum();
    expect(list.status, LoadStatus.error);
    api.failLocals = false;
    await list.reload();
    expect(list.status, LoadStatus.ready);

    // 더 보기 오류: 받은 것은 그대로, 다시 부르면 같은 cursor 로
    api.failMore = true;
    await list.loadMore();
    expect(list.more, MoreStatus.error);
    expect(list.items, hasLength(20));
    api.failMore = false;
    await list.loadMore();
    expect(list.more, MoreStatus.idle);
    expect(list.items, hasLength(40));
  });

  test('size 는 늘 20(서버 상한 50 안), 처음엔 cursor 없이 · 다음엔 받은 cursor 그대로', () {
    expect(pageSize, inInclusiveRange(1, 50));
    expect(pageQuery({'section': 'oreum', 'filter': null}, size: pageSize), '?section=oreum&size=20');
    expect(pageQuery({'section': 'oreum', 'filter': '보통'}, cursor: 20, size: pageSize), endsWith('cursor=20&size=20'));
  });
}
