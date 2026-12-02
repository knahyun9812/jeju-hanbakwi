// 웹 web/src/lib/culture.test.ts 와 같은 경우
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
}
