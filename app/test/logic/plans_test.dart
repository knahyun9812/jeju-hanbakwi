// 갈 날 계산 테스트(웹 lib/plans.test.ts 와 같은 경우)
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/logic/plans.dart';

void main() {
  group('parsePlans', () {
    test('저장된 갈 날을 읽는다', () {
      expect(parsePlans('{"a":"2026-12-20","b":"2027-01-02"}'), {'a': '2026-12-20', 'b': '2027-01-02'});
    });
    test('비었거나 깨진 글 · 날짜가 이상한 칸은 버린다', () {
      expect(parsePlans(null), isEmpty);
      expect(parsePlans('{망가짐'), isEmpty);
      expect(parsePlans('[1,2]'), isEmpty);
      expect(parsePlans('{"a":"내일","b":3,"c":"2026-12-01"}'), {'c': '2026-12-01'});
    });
    test('저장한 글을 다시 읽으면 같은 표(웹과 같은 모양)', () {
      expect(encodePlans({'a': '2026-12-20'}), '{"a":"2026-12-20"}');
      expect(parsePlans(encodePlans({'a': '2026-12-20'})), {'a': '2026-12-20'});
    });
  });

  test('setPlan · clearPlan: 정하고 바꾸고 지운다(원래 표는 그대로)', () {
    final one = setPlan({}, 'a', '2026-12-20');
    final two = setPlan(one, 'a', '2026-12-24');
    expect(one, {'a': '2026-12-20'});
    expect(two, {'a': '2026-12-24'});
    expect(clearPlan(two, 'a'), isEmpty);
    expect(clearPlan(two, '없음'), two);
  });
}
