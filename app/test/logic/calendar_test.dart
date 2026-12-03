// 내 캘린더 계산 테스트(웹 lib/calendar.test.ts 와 같은 경우)
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/logic/calendar.dart';
import 'package:jeju_hanbakwi/logic/visited.dart';
import 'package:jeju_hanbakwi/models/festival.dart' show DateRange;

void main() {
  group('달 계산', () {
    test('달 옮기기 (해 넘김)', () {
      expect(monthOf('2026-12-05'), '2026-12');
      expect(shiftMonth('2026-12', 1), '2027-01');
      expect(shiftMonth('2027-01', -1), '2026-12');
      expect(shiftMonth('2026-03', -14), '2025-01');
    });
    test('달의 칸: 일요일 시작, 7칸씩, 그 달이 아니면 null', () {
      final weeks = monthGrid('2026-12'); // 12월 1일은 화요일, 31일까지
      expect(weeks.every((w) => w.length == 7), isTrue);
      expect(weeks.first, [null, null, '2026-12-01', '2026-12-02', '2026-12-03', '2026-12-04', '2026-12-05']);
      expect(weeks.expand((w) => w).whereType<String>(), hasLength(31));
      expect(weeks.last.sublist(0, 5), ['2026-12-27', '2026-12-28', '2026-12-29', '2026-12-30', '2026-12-31']);
      expect(monthGrid('2027-02').expand((w) => w).whereType<String>(), hasLength(28));
      expect(monthGrid('2028-02').expand((w) => w).whereType<String>(), hasLength(29)); // 윤년
    });
  });

  const input = CalendarInput(
    places: [
      CalendarPlace('show', '겨울 전시', DateRange('2026-11-28', '2026-12-10')),
      CalendarPlace('pop', '팝업', DateRange('2026-12-05', '2026-12-06')),
      CalendarPlace('late', '늦은 공연', DateRange('2026-12-11', '2027-01-03')),
      CalendarPlace('oreum', '새별오름'),
      CalendarPlace('done', '다녀온 전시', DateRange('2026-12-01', '2026-12-31')),
    ],
    wish: ['show', 'pop', 'late', 'oreum'],
    plans: {'pop': '2026-12-05', 'oreum': '2026-12-05', 'done': '2026-12-05'},
    visits: [
      Visit('done', '2026-12-05'),
      Visit('gone', '2026-12-05'), // 끝나서 이름을 모르는 곳
    ],
  );

  group('dayItems', () {
    test('다녀온 날 → 갈 날 → 기간 순으로 모은다', () {
      expect(dayItems('2026-12-05', input), const [
        DayItem('done', '다녀온 전시', DayItemType.visit),
        DayItem('pop', '팝업', DayItemType.plan),
        DayItem('oreum', '새별오름', DayItemType.plan),
        DayItem('show', '겨울 전시', DayItemType.period),
        DayItem('pop', '팝업', DayItemType.period),
      ]);
    });
    test('다녀온 곳의 기간 · 갈 날은 찍지 않는다, 없는 날은 빈 목록', () {
      expect(dayItems('2026-12-20', input), const [DayItem('late', '늦은 공연', DayItemType.period)]);
      expect(
        dayItems(
          '2026-12-25',
          CalendarInput(places: input.places, wish: const [], plans: input.plans, visits: input.visits),
        ),
        isEmpty,
      );
    });
  });

  test('periodBands: 그 기간에 걸친 것만, 겹치지 않으면 같은 줄을 다시 쓴다', () {
    expect(periodBands('2026-12-01', '2026-12-31', input), const [
      PeriodBand('show', '겨울 전시', '2026-11-28', '2026-12-10', 0),
      PeriodBand('pop', '팝업', '2026-12-05', '2026-12-06', 1),
      PeriodBand('late', '늦은 공연', '2026-12-11', '2027-01-03', 0),
    ]);
    expect(periodBands('2027-02-01', '2027-02-28', input), isEmpty);
  });

  test('periodBands: 주마다 나누면 앞에서 끝난 띠의 줄을 비워 위로 올린다', () {
    // 12.13 ~ 19 주: 겨울 전시 · 팝업은 끝났으니 늦은 공연이 맨 위 줄
    expect(periodBands('2026-12-13', '2026-12-19', input), const [
      PeriodBand('late', '늦은 공연', '2026-12-11', '2027-01-03', 0),
    ]);
  });
}
