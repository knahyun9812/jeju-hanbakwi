import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/app_scope.dart';
import 'package:jeju_hanbakwi/controllers/culture_store.dart';
import 'package:jeju_hanbakwi/controllers/festival_explorer.dart';
import 'package:jeju_hanbakwi/models/festival.dart';

import '../support.dart';

void main() {
  late FestivalExplorer explorer;
  final show = make('show', [12], kind: FestivalKind.exhibition, indoor: true, dates: const DateRange('2026-12-05', '2026-12-06'));
  final flower = make('flower', [4], tags: ['꽃']);

  setUp(() async {
    final store = CultureStore(api: FakeApi(festivals: [show, flower]), clock: () => '2026-12-02');
    await store.load();
    explorer = FestivalExplorer(store: store);
  });

  test('처음엔 전체 · 곧 열리는 순', () {
    expect(explorer.category, '전체');
    expect(explorer.festivals.map((f) => f.id), ['show', 'flower']);
  });

  test('분류 칸을 고르면 분야 또는 성격으로 거른다', () {
    explorer.setCategory('전시·예술');
    expect((explorer.category, explorer.filter.genre), ('전시·예술', FestivalGenre.art));
    expect(explorer.festivals.map((f) => f.id), ['show']);
    explorer.setCategory('꽃 축제');
    expect((explorer.filter.genre, explorer.filter.tag), (null, '꽃'));
    expect(explorer.festivals.map((f) => f.id), ['flower']);
  });

  test('목차의 칸마다 개수(없는 칸은 0)', () {
    expect(explorer.genreCounts[FestivalGenre.art], 1);
    expect(explorer.genreCounts[FestivalGenre.festival], 1);
    expect(explorer.genreCounts[FestivalGenre.space], 0);
  });

  test('달과 날짜는 함께 고를 수 없다(하나를 고르면 다른 하나를 비움)', () {
    explorer.setWhen('weekend');
    expect(explorer.whenText, '이번 주말 12.5(토) ~ 12.6(일)');
    explorer.setMonth(4);
    expect((explorer.filter.month, explorer.filter.when), (4, null));
    explorer.setWhen('today');
    expect((explorer.filter.month, explorer.filter.when), (null, 'today'));
  });

  test('홈에서 온 요청으로 처음부터 다시 거른다 · 조건 지우기', () {
    explorer.setRegion('서귀포시');
    explorer.apply(const FestivalsRequest(genre: FestivalGenre.art, when: 'weekend', indoorOnly: true));
    expect(explorer.filter.region, '전체');
    expect(explorer.festivals.map((f) => f.id), ['show']);
    explorer.reset();
    expect(explorer.festivals, hasLength(2));
  });
}
