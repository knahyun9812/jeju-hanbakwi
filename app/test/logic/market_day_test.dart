// 웹 web/src/lib/marketDay.test.ts 와 같은 경우
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/logic/market_day.dart';

void main() {
  test('끝자리로 장날 판단 (10 · 20 · 30일은 10, 31일은 1)', () {
    expect(isMarketDay('2026-12-07', [2, 7]), isTrue);
    expect(isMarketDay('2026-12-22', [2, 7]), isTrue);
    expect(isMarketDay('2026-12-30', [5, 10]), isTrue);
    expect(isMarketDay('2026-12-31', [1, 6]), isTrue);
    expect(isMarketDay('2026-12-31', [5, 10]), isFalse);
  });

  test('다음 장날: 오늘이 장날이면 오늘, 달 · 해를 넘겨도 셈', () {
    expect(nextMarketDay('2026-12-03', [3, 8]), '2026-12-03');
    expect(nextMarketDay('2026-12-03', [2, 7]), '2026-12-07');
    // 31일 다음은 1일: 5 · 10 장은 1월 5일까지 기다림
    expect(nextMarketDay('2026-12-31', [5, 10]), '2027-01-05');
    expect(nextMarketDay('2026-11-30', [1, 6]), '2026-12-01');
    expect(nextMarketDay('2026-12-03', []), isNull);
  });

  test('표시 글', () {
    expect(marketDaysText([2, 7]), '2 · 7일');
    expect(marketDayLabel('2026-12-03', '2026-12-03'), '오늘 열려요');
    expect(marketDayLabel('2026-12-09', '2026-12-03'), '다음 장 12월 9일');
    expect(marketDayLabel(null, '2026-12-03'), '');
  });
}
