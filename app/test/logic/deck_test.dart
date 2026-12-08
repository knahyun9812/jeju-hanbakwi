import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/logic/deck.dart';

void main() {
  test('두 개씩 묶고, 홀수면 마지막 장은 하나', () {
    expect(pairs([1, 2, 3, 4, 5]), [
      [1, 2],
      [3, 4],
      [5],
    ]);
    expect(pairs(<int>[]), isEmpty);
  });

  test('몇 번째 카드들인지(웹과 같은 글)', () {
    expect(pairCounter(0, 12), '1–2 / 12');
    expect(pairCounter(5, 11), '11 / 11');
    expect(pairCounter(0, 0), '0 / 0');
  });
}
