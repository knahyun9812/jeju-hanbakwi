// 웹 web/src/lib/when.test.ts 와 같은 경우
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/logic/when.dart';
import 'package:jeju_hanbakwi/models/festival.dart';

import '../support.dart';

void main() {
  test('오늘 날짜는 한국 시간으로(UTC 로는 11월 30일 밤이어도 12월 1일)', () {
    expect(jejuToday(DateTime.utc(2026, 11, 30, 20)), '2026-12-01');
    expect(jejuToday(DateTime.utc(2026, 11, 30, 14, 59)), '2026-11-30');
  });

  test('요일 · 날짜 더하기 · 날 수 (달 · 해 넘김)', () {
    expect(weekday('2026-12-01'), 2); // 화요일
    expect(addDays('2026-12-31', 1), '2027-01-01');
    expect(shortDay('2026-12-05'), '12.5(토)');
    expect(daysBetween('2026-12-31', '2027-01-01'), 1);
    expect(daysBetween('2026-11-30', '2026-11-30'), 0);
  });

  test('이번 주말: 평일 → 다가오는 토 · 일, 토요일 → 토 · 일, 일요일 → 그날만', () {
    expect(weekendDays('2026-12-01'), ['2026-12-05', '2026-12-06']);
    expect(weekendDays('2026-12-05'), ['2026-12-05', '2026-12-06']);
    expect(weekendDays('2026-12-06'), ['2026-12-06']);
  });

  test('When → 날짜들 · 제목 글', () {
    expect(daysFor('weekend', '2026-12-01'), ['2026-12-05', '2026-12-06']);
    expect(daysFor(null, '2026-12-01'), isNull);
    expect(whenLabel('today', '2026-12-02'), '오늘 12.2(수)');
    expect(whenLabel('weekend', '2026-12-01'), '이번 주말 12.5(토) ~ 12.6(일)');
    expect(whenLabel('2026-12-09', '2026-12-01'), '12.9(수)');
  });

  test('팝업 · 전시 · 공연은 기간 안이면(첫날 · 마지막 날 포함)', () {
    final show = make('s', [12], dates: const DateRange('2026-12-05', '2026-12-10'));
    expect(isOnDay(show, '2026-12-05'), isTrue);
    expect(isOnDay(show, '2026-12-10'), isTrue);
    expect(isOnDay(show, '2026-12-11'), isFalse);
  });

  test('축제는 개최 기간의 월-일로 예상(해를 넘기는 것도)', () {
    const april = DateRange('2026-04-04', '2026-04-05');
    expect(isOnDay(make('a', [4], lastHeld: april), '2027-04-05'), isTrue);
    expect(isOnDay(make('a', [4], lastHeld: april), '2026-12-05'), isFalse);
    expect(isOnDay(make('a', [12, 1], lastHeld: const DateRange('2026-12-20', '2027-01-10')), '2027-01-03'), isTrue);
    expect(isOnDay(make('a', [4]), '2026-12-05'), isFalse);
  });
}
