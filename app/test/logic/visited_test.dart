// 다녀온 곳 계산 테스트(웹 lib/visited.test.ts 와 같은 경우)
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/logic/visited.dart';

void main() {
  group('parseVisited', () {
    test('저장된 기록을 읽고, 같은 id 는 앞의 것만', () {
      const raw = '[{"id":"a","date":"2026-12-03"},{"id":"a","date":"2026-11-01"},{"id":"b","date":"2026-11-20"}]';
      expect(parseVisited(raw), [const Visit('a', '2026-12-03'), const Visit('b', '2026-11-20')]);
    });
    test('비었거나 깨진 글 · 날짜가 이상한 줄은 버린다', () {
      expect(parseVisited(null), isEmpty);
      expect(parseVisited('{망가짐'), isEmpty);
      expect(parseVisited('{"a":1}'), isEmpty);
      expect(parseVisited('[null, 3, {"id":"a"}, {"id":"b","date":"어제"}, {"id":"c","date":"2026-12-01"}]'), [
        const Visit('c', '2026-12-01'),
      ]);
    });
    test('저장할 글로 바꿨다가 다시 읽으면 그대로(웹과 같은 JSON 모양)', () {
      final visits = [const Visit('a', '2026-12-03')];
      expect(encodeVisited(visits), '[{"id":"a","date":"2026-12-03"}]');
      expect(parseVisited(encodeVisited(visits)), visits);
    });
  });

  group('markVisited · unmarkVisited', () {
    test('맨 앞에 기록하고, 이미 있으면 날짜만 새로', () {
      final two = markVisited(markVisited([], 'a', '2026-12-01'), 'b', '2026-12-02');
      expect([for (final v in two) v.id], ['b', 'a']);
      expect(markVisited(two, 'a', '2026-12-03'), [const Visit('a', '2026-12-03'), const Visit('b', '2026-12-02')]);
    });
    test('되돌리면 기록에서 빠진다', () {
      expect(unmarkVisited([const Visit('a', '2026-12-01')], 'a'), isEmpty);
    });
  });

  test('wishIds: 하트 목록에서 다녀온 곳은 뺀다(순서 유지)', () {
    expect(wishIds(['c', 'b', 'a'], [const Visit('b', '2026-12-01')]), ['c', 'a']);
  });
}
