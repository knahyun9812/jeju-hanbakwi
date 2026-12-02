// 웹 web/src/lib/festivalMap.test.ts 와 같은 경우
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/logic/festival_map.dart';
import 'package:jeju_hanbakwi/models/festival.dart';

import '../support.dart';

void main() {
  final sample = [make('now', [11]), make('later', [4]), make('soon', [12])];

  test('핀 시기: 이번 달 · 다음 달(해를 넘겨도) · 그 뒤', () {
    expect(pinStatus(make('a', [11]), 11), PinStatus.now);
    expect(pinStatus(make('a', [12, 1]), 11), PinStatus.soon);
    expect(pinStatus(make('a', [1]), 12), PinStatus.soon);
    expect(pinStatus(make('a', [4]), 11), PinStatus.later);
  });

  test('이번 달 핀이 맨 위에 그려지도록 마지막에 온다', () {
    expect(festivalPins(sample, '2026-11-30').map((p) => p.status), [PinStatus.later, PinStatus.soon, PinStatus.now]);
  });

  test('팝업 핀: 날짜 · 둥근 네모 · 표시 · 상세 먼저', () {
    final pop = make('p', [12], dates: const DateRange('2026-12-05', '2026-12-25'));
    final pin = festivalPins([pop], '2026-11-30').single;
    expect(pin.period, '12.5 ~ 12.25');
    expect(pin.square, isTrue);
    expect(pin.label, '기간 한정 팝업');
    expect(pin.links.first.festivalId, 'p');
    expect(pin.links.last.genre, FestivalGenre.popup);
    expect(pin.links.last.label, '팝업 목록에서 보기');
    expect(pin.status, PinStatus.soon);
  });

  test('끝난 팝업은 지도에서 뺀다', () {
    final ended = make('e', [10], dates: const DateRange('2026-10-01', '2026-10-31'));
    expect(festivalPins([ended, ...sample], '2026-11-30').map((p) => p.id), isNot(contains('e')));
  });

  test('같은 공연장의 전시 · 공연은 핀 하나로 묶는다', () {
    Festival at(String id, FestivalKind kind, String place, DateRange dates, List<int> months) =>
        make(id, months, kind: kind, place: place, lat: 33.5, lng: 126.53, dates: dates);
    final pins = festivalPins([
      at('e1', FestivalKind.exhibition, '제주문예회관 제1전시실', const DateRange('2026-12-05', '2026-12-10'), [12]),
      at('p1', FestivalKind.performance, '제주문예회관 대극장', const DateRange('2026-12-08', '2026-12-08'), [12]),
      at('p2', FestivalKind.performance, '제주문예회관 대극장', const DateRange('2027-01-09', '2027-01-09'), [1]),
      ...sample,
    ], '2026-12-01');
    final venue = pins.firstWhere((p) => p.id.startsWith('venue-'));
    expect(pins, hasLength(4));
    expect(venue.name, '제주문예회관');
    expect(venue.period, '전시 1 · 공연 2');
    expect(venue.icon, 'theater');
    expect(venue.status, PinStatus.now);
    expect(venue.links.map((l) => l.genre), [FestivalGenre.art, FestivalGenre.music]);
    expect(venue.links.map((l) => l.label), ['전시·예술 목록에서 보기', '공연·음악 목록에서 보기']);
  });

  test('시기별 개수 · 지도 주소', () {
    expect(countByStatus(festivalPins(sample, '2026-11-30')), {PinStatus.now: 1, PinStatus.soon: 1, PinStatus.later: 1, PinStatus.always: 0});
    expect(osmUrl(33.5, 126.53), 'https://www.openstreetmap.org/?mlat=33.5&mlon=126.53#map=17/33.5/126.53');
  });

  test('공연장 이름은 장소들의 같은 앞부분 낱말까지', () {
    expect(venueName(['제주문예회관 대극장', '제주문예회관 제1전시실 · 제2전시실']), '제주문예회관');
    expect(venueName(['문화공간 양', '문화공간 양']), '문화공간 양');
    expect(venueName(['헌마공신 김만일기념관']), '헌마공신 김만일기념관');
    expect(venueName(['가 나', '다 라']), '가 나');
  });

  test('문화공간도 지도에: 늘 열린 곳 색(always) · 「문화공간」 표시 · 상시 운영, 행사 핀보다 아래에', () {
    final book = make('book', [for (var m = 1; m <= 12; m++) m], kind: FestivalKind.space);
    final show = make('show', [12], kind: FestivalKind.exhibition, dates: const DateRange('2026-12-01', '2026-12-20'));
    final pins = festivalPins([show, book], '2026-12-02');
    expect(pins.first.id, 'book'); // 맨 아래(먼저 그림)
    expect([pins.first.status, pins.first.label, pins.first.period], [PinStatus.always, '문화공간', '상시 운영']);
    expect(countByStatus(pins), {PinStatus.now: 1, PinStatus.soon: 0, PinStatus.later: 0, PinStatus.always: 1});
  });

  test('공연장 핀 색: 가장 많은 분야, 같으면 먼저 나온 분야 (웹과 같음)', () {
    expect(mainGenre([FestivalGenre.art, FestivalGenre.music, FestivalGenre.music]), FestivalGenre.music);
    expect(mainGenre([FestivalGenre.heritage, FestivalGenre.art]), FestivalGenre.heritage);
  });

  test('핀 색은 그 행사의 분야', () {
    final pins = festivalPins([make('n', [12], genre: FestivalGenre.nature)], '2026-12-01');
    expect(pins.single.genre, FestivalGenre.nature);
  });
}
