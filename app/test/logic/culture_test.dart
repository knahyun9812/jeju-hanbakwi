// 웹 web/src/lib/culture.test.ts · popups.test.ts 와 같은 경우
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/logic/culture.dart';
import 'package:jeju_hanbakwi/models/festival.dart';

import '../support.dart';

void main() {
  const today = '2026-12-01';
  final sample = [
    make('open-show', [11, 12], kind: FestivalKind.exhibition, dates: const DateRange('2026-11-28', '2026-12-03')),
    make('soon-show', [12], kind: FestivalKind.exhibition, dates: const DateRange('2026-12-05', '2026-12-10')),
    make('far-show', [2], kind: FestivalKind.exhibition, dates: const DateRange('2027-02-13', '2027-02-18')),
    make('ended-show', [11], kind: FestivalKind.exhibition, dates: const DateRange('2026-11-14', '2026-11-26')),
    make('concert', [12], kind: FestivalKind.performance, dates: const DateRange('2026-12-08', '2026-12-08')),
    make('penguin', [12]),
    make('snow', [1]),
    make('canola', [4]),
  ];
  List<String> ids(List<Festival> list) => [for (final f in list) f.id];

  test('전시·예술: 열린 것 → 한 달 안에 시작하는 것, 끝난 것 · 먼 것은 빼고', () {
    expect(ids(upcomingByGenre(sample, FestivalGenre.art, today)), ['open-show', 'soon-show']);
    expect(ids(upcomingByGenre(sample, FestivalGenre.music, today)), ['concert']);
  });

  test('축제·행사: 이번 달 · 다음 달(가까운 순), 없으면 빈 목록', () {
    expect(ids(upcomingByGenre(sample, FestivalGenre.festival, today)), ['penguin', 'snow']);
    expect(upcomingByGenre(sample, FestivalGenre.space, today), isEmpty);
  });

  test('한 칸에 전시와 축제가 섞이면 날짜가 정해진 전시가 먼저', () {
    final mixed = [
      make('old-town', [12], genre: FestivalGenre.heritage),
      make('history-show', [12],
          kind: FestivalKind.exhibition, genre: FestivalGenre.heritage, dates: const DateRange('2026-11-30', '2026-12-20')),
    ];
    expect(ids(upcomingByGenre(mixed, FestivalGenre.heritage, today)), ['history-show', 'old-town']);
  });

  test('칸마다 개수(끝난 것은 세지 않음, 없는 칸은 0) · 핀 모양별 개수', () {
    expect(countByGenre(sample, today), {
      FestivalGenre.art: 3,
      FestivalGenre.music: 1,
      FestivalGenre.film: 0,
      FestivalGenre.festival: 3,
      FestivalGenre.hobby: 0,
      FestivalGenre.space: 0,
      FestivalGenre.nature: 0,
      FestivalGenre.heritage: 0,
      FestivalGenre.popup: 0,
    });
    expect(countPinShapes(sample, today), (yearly: 3, dated: 4));
  });

  test('열린 것(곧 끝나는 것부터) → 곧 열릴 것(먼저 시작하는 것부터), 31일보다 먼 것은 빼고', () {
    final list = [
      make('festival', [12]),
      make('open-long', [12], dates: const DateRange('2026-11-01', '2027-01-31')),
      make('open-short', [12], dates: const DateRange('2026-11-20', '2026-12-03')),
      make('soon-late', [12], dates: const DateRange('2026-12-20', '2026-12-31')),
      make('soon-early', [12], dates: const DateRange('2026-12-01', '2026-12-31')),
      make('far', [3], dates: const DateRange('2027-03-01', '2027-03-31')),
    ];
    expect(ids(upcomingDated(list, '2026-11-30')), ['open-short', 'open-long', 'soon-early', 'soon-late']);
    expect(ids(upcomingDated(list, '2026-11-30', withinDays: 5)), ['open-short', 'open-long', 'soon-early']);
  });

  test('상태 글: 진행 중 · 마지막 날 · D-n, 축제는 달 표시', () {
    String status(String start, String end) => datedStatusText(make('x', [12], dates: DateRange(start, end)), '2026-11-30');
    expect(status('2026-11-20', '2027-01-04'), '진행 중 · 1.4까지');
    expect(status('2026-11-01', '2026-11-30'), '오늘 마지막 날');
    expect(status('2026-12-01', '2026-12-31'), 'D-1 · 12.1 시작');
    expect(cultureStatusText(sample[0], today), '진행 중 · 12.3까지');
    expect(cultureStatusText(sample[1], today), 'D-4 · 12.5 시작');
    expect(cultureStatusText(sample[5], today), '이번 달 열려요');
    expect(cultureStatusText(sample[7], today), '4월');
  });
}
