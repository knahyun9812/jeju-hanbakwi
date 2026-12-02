import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/controllers/culture_store.dart';

import '../support.dart';

void main() {
  test('목록과 날씨를 불러오면 ready', () async {
    final api = FakeApi(festivals: [make('a', [12])], rainy: true);
    final store = CultureStore(api: api, clock: () => '2026-12-02');
    await store.load();
    await Future<void>.delayed(Duration.zero); // 날씨는 따로 받으므로 한 번 더 기다립니다.
    expect(store.status, LoadStatus.ready);
    expect(store.festivals.single.id, 'a');
    expect(store.weather!.rainyToday, isTrue);
    expect(store.today, '2026-12-02');
  });

  test('서버가 꺼져 있으면 error, 다시 불러오면 ready', () async {
    final api = FakeApi(festivals: [make('a', [12])], failFestivals: true);
    final store = CultureStore(api: api, clock: () => '2026-12-02');
    await store.load();
    expect(store.status, LoadStatus.error);
    expect(store.error, contains('연결할 수 없어요'));

    api.failFestivals = false;
    await store.load();
    expect(store.status, LoadStatus.ready);
    expect(api.festivalCalls, 2);
  });

  test('날씨가 실패해도 목록은 그대로(날씨만 null)', () async {
    final store = CultureStore(api: FakeApi(festivals: [make('a', [12])], failWeather: true), clock: () => '2026-12-02');
    await store.load();
    await Future<void>.delayed(Duration.zero);
    expect(store.status, LoadStatus.ready);
    expect(store.weather, isNull);
  });

  test('화면이 닫힌 뒤 늦게 온 응답은 무시한다(오류 없음)', () async {
    final store = CultureStore(api: FakeApi(festivals: [make('a', [12])]), clock: () => '2026-12-02');
    final loading = store.load();
    store.dispose();
    await loading;
    expect(store.festivals, isEmpty);
  });
}
