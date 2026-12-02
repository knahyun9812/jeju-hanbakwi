// 나만의 리스트(즐겨찾기): 담기 · 빼기 · 저장 · 담은 순서 (웹 web/src/lib/favorites.test.ts 와 같은 경우)
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/controllers/favorites_controller.dart';
import 'package:jeju_hanbakwi/logic/favorites.dart';

import '../support.dart';

void main() {
  test('없으면 맨 앞에 담고, 있으면 뺀다', () {
    expect(toggleFavorite(['a'], 'b'), ['b', 'a']);
    expect(toggleFavorite(['b', 'a'], 'b'), ['a']);
  });

  test('담은 순서대로, 서버에 없는 id 는 건너뛴다', () {
    final list = [
      make('a', [1]),
      make('b', [1]),
      make('c', [1]),
    ];
    expect(
      [
        for (final f in pickFavorites(list, ['c', 'gone', 'a'])) f.id,
      ],
      ['c', 'a'],
    );
  });

  test('컨트롤러: 저장된 것을 읽고, 누르면 저장소에도 씀', () async {
    final storage = MemoryFavoritesStorage(['old']);
    final c = FavoritesController(storage: storage);
    await c.load();
    expect(c.has('old'), isTrue);
    await c.toggle('new');
    expect(c.ids, ['new', 'old']);
    expect(storage.saved, ['new', 'old']);
    await c.toggle('old');
    expect(c.has('old'), isFalse);
  });

  test('저장소를 못 읽으면 빈 목록(화면이 죽지 않게)', () async {
    final c = FavoritesController(storage: MemoryFavoritesStorage([], true));
    await c.load();
    expect(c.ids, isEmpty);
  });
}
