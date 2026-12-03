// 웹 web/src/lib/localPlaces.test.ts 와 같은 경우
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/logic/local_places.dart';
import 'package:jeju_hanbakwi/models/local_place.dart';

import '../support.dart';

void main() {
  final jungmun = local('m-jm', 'market', name: '중문오일시장', marketDays: [3, 8]);
  final jeju = local('m-jj', 'market', name: '제주시민속오일시장', marketDays: [2, 7]);
  final gosung = local('m-gs', 'market', name: '고성오일시장', marketDays: [4, 9]);

  test('칸마다 개수', () {
    final counts = countBySection([jungmun, jeju, local('o', 'oreum')]);
    expect(counts[LocalSection.market], 2);
    expect(counts[LocalSection.oreum], 1);
    expect(counts[LocalSection.myth], 0);
  });

  test('오일장: 오늘 서는 장 · 다음 장날 순 줄 세우기', () {
    expect(isOpenToday(jungmun, '2026-12-03'), isTrue);
    expect(isOpenToday(jeju, '2026-12-03'), isFalse);
    expect(sortMarkets([jeju, gosung, jungmun], '2026-12-03').map((p) => p.id), ['m-jm', 'm-gs', 'm-jj']);
  });

  test('서버의 다음 장날이 낡아도 오늘로 다시 셈 (자정을 넘긴 화면)', () {
    expect(placeLine(jungmun, '2026-12-04'), '장날 3 · 8일 · 다음 장 12월 8일');
    expect(placeLine(jungmun, '2026-12-03'), '장날 3 · 8일 · 오늘 열려요');
  });

  test('지도 핀: 칸 색, 오늘 서는 장은 크게 · 맨 위', () {
    final pins = localPins([jungmun, jeju], '2026-12-03');
    expect(pins.map((p) => (p.id, p.big)), [('m-jj', false), ('m-jm', true)]);
    expect(pins.first.section, LocalSection.market);
    expect(pins.first.links.single.localId, 'm-jj');
  });

  test('오일장이 아니면 한 줄은 소개', () {
    expect(placeLine(local('o', 'oreum', summary: '작은 오름'), '2026-12-03'), '작은 오름');
  });
}
