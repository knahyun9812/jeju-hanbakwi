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

  group('칸 거르개', () {
    LocalPlace oreum(String id, String effort) => local(
      id,
      'oreum',
      oreum: {'relative_m': 1, 'altitude_m': 1, 'effort': effort, 'parking': null, 'toilet': null},
    );
    final list = [oreum('a', '가볍게'), oreum('b', '보통'), oreum('c', '땀 좀 나요'), oreum('d', '보통')];
    List<String> ids(List<LocalPlace> ps) => [for (final p in ps) p.id];

    test('오름: 걷기 부담으로', () {
      expect(sectionFilters[LocalSection.oreum]!.map((f) => f.label), ['가볍게', '보통', '땀 좀 나요']);
      expect(ids(applyFilter(list, LocalSection.oreum, '보통')), ['b', 'd']);
      expect(ids(applyFilter(list, LocalSection.oreum, '땀 좀 나요')), ['c']);
    });

    test('「전체」(null) · 그 칸에 없는 거르개는 그대로', () {
      expect(applyFilter(list, LocalSection.oreum, null), hasLength(4));
      expect(applyFilter(list, LocalSection.market, '보통'), hasLength(4));
    });

    test('해수욕장: 한적한 곳만, 해수욕 철은 6~8월', () {
      LocalPlace beach(String id, String crowd) => local(
        id,
        'beach',
        beach: {'sand_m': 1, 'shower': true, 'parking': 1, 'visitors_last_year': 1, 'crowd': crowd},
      );
      final beaches = [beach('a', '한적해요'), beach('b', '붐벼요'), beach('c', '보통')];
      expect(ids(applyFilter(beaches, LocalSection.beach, 'quiet')), ['a']);
      expect(isBeachSeason('2026-06-01'), isTrue);
      expect(isBeachSeason('2026-08-31'), isTrue);
      expect(isBeachSeason('2026-09-01'), isFalse);
      expect(isBeachSeason('2026-12-03'), isFalse);
    });

    test('올레길: 짧은 길(10km 이하) · 섬 코스, 카드 한 줄', () {
      LocalPlace course(String id, num km, bool island, {String end = '나'}) => local(
        id,
        'olle',
        course: {'number': id, 'distance_km': km, 'hours': '3시간', 'start': '가', 'end': end, 'island': island},
      );
      final courses = [
        course('1', 15.1, false),
        course('10-1', 4.3, true),
        course('9', 7.5, false),
        course('18-1', 18.2, true),
      ];
      expect(ids(applyFilter(courses, LocalSection.olle, 'short')), ['10-1', '9']);
      expect(ids(applyFilter(courses, LocalSection.olle, 'island')), ['10-1', '18-1']);
      expect(placeLine(courses[0], '2026-12-03'), '15.1km · 3시간 · 가 → 나');
      // 원본에 도착지가 빈 코스(18-2)는 출발지만, 10.0 은 "10"
      expect(placeLine(course('18-2', 10, true, end: ''), '2026-12-03'), '10km · 3시간 · 가');
    });

    test('향토음식: 메뉴 낱말 묶음으로 거르기 (국에 국수는 안 걸림)', () {
      final shops = [
        local('a', 'food', menus: ['성게국', '보말국']),
        local('b', 'food', menus: ['고기국수']),
        local('c', 'food', menus: ['고등어(구이·조림)', '갈치조림']),
        local('d', 'food', menus: ['자리물회', '돔베고기']),
      ];
      expect(sectionFilters[LocalSection.food]!.map((f) => f.label), ['갈치', '고등어', '국', '물회', '고기']);
      expect(ids(applyFilter(shops, LocalSection.food, '국')), ['a']);
      expect(ids(applyFilter(shops, LocalSection.food, '고기')), ['b', 'd']);
      expect(ids(applyFilter(shops, LocalSection.food, '고등어')), ['c']);
    });

    test('신화와 박물관: 신화 · 해녀 · 4·3 · 무료 관람', () {
      final spots = [
        local('samseong', 'myth', tags: ['신화']),
        local('haenyeo', 'myth', tags: ['해녀']),
        local('peace', 'myth', tags: ['4·3', '무료']),
        local('museum', 'myth', tags: ['역사', '무료']),
      ];
      expect(ids(applyFilter(spots, LocalSection.myth, '신화')), ['samseong']);
      expect(ids(applyFilter(spots, LocalSection.myth, '해녀')), ['haenyeo']);
      expect(ids(applyFilter(spots, LocalSection.myth, '4·3')), ['peace']);
      expect(ids(applyFilter(spots, LocalSection.myth, '무료')), ['peace', 'museum']);
    });
  });
}
