// 나눠 받기 계산(웹 lib/paging.test.ts 와 같은 규칙)
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/logic/paging.dart';

void main() {
  test('처음 요청에는 cursor 를 보내지 않고, 다음엔 받은 cursor 와 같은 조건을 붙인다', () {
    expect(pageQuery({'genre': 'art'}, size: 20), '?genre=art&size=20');
    expect(pageQuery({'genre': 'art'}, cursor: 40, size: 20), '?genre=art&cursor=40&size=20');
    expect(pageQuery({}), '');
  });

  test('빈 값(null · 빈 글자 · false)은 빼고 앞뒤 빈칸을 지운다', () {
    expect(pageQuery({'q': '  감귤 ', 'region': null, 'indoor': false, 'tag': ''}), '?q=${Uri.encodeQueryComponent('감귤')}');
  });

  test('같은 id 는 한 번만 붙는다', () {
    expect(appendUnique([1, 2, 3], [3, 4, 4, 5], (n) => n), [1, 2, 3, 4, 5]);
  });

  test('{items, next_cursor, total} 읽기 · 마지막 묶음은 null · 모르는 항목은 건너뜀', () {
    final page = Page.fromJson<int>(
      {
        'items': [
          {'n': 1},
          {'n': -1},
          {'n': 2},
        ],
        'next_cursor': null,
        'total': 2,
      },
      (json) => (json['n'] as int) > 0 ? json['n'] as int : null,
    );
    expect(page.items, [1, 2]);
    expect(page.nextCursor, isNull);
    expect(page.total, 2);
  });
}
