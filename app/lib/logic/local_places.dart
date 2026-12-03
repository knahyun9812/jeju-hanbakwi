// 특별한 제주(오일장 · 오름 · 해수욕장 · 올레길 · 향토음식 · 신화와 박물관) 화면 계산.
// 지도 · 카드 그리기와 떼어 두어 화면 없이 테스트합니다. 웹 web/src/lib/localPlaces.ts 와 같은 규칙.
// 날짜는 "2026-12-03" 글자(제주 날짜)입니다.
import '../models/festival.dart' show FestivalGenre;
import '../models/local_place.dart';
import 'festival_map.dart';
import 'market_day.dart';

/// 칸마다 몇 곳인지(칩 옆 숫자)
Map<LocalSection, int> countBySection(List<LocalPlace> places) {
  final counts = {for (final s in LocalSection.values) s: 0};
  for (final p in places) {
    counts[p.section] = counts[p.section]! + 1;
  }
  return counts;
}

/// 다음 장날: 서버 값 대신 오늘로 다시 셉니다(화면을 켜 둔 채 자정을 넘기면 서버 값이 낡아서). 오일장이 아니면 null.
String? placeNextMarketDay(LocalPlace place, String today) {
  final days = place.marketDays;
  return days == null ? null : nextMarketDay(today, days);
}

/// 오늘 서는 장인지
bool isOpenToday(LocalPlace place, String today) => placeNextMarketDay(place, today) == today;

/// 오일장 줄 세우기: 다음 장날이 가까운 순(오늘 서는 장이 맨 위), 같으면 이름 순
List<LocalPlace> sortMarkets(List<LocalPlace> places, String today) {
  String key(LocalPlace p) => placeNextMarketDay(p, today) ?? '9999';
  return [...places]..sort((a, b) {
    final byDay = key(a).compareTo(key(b));
    return byDay != 0 ? byDay : a.name.compareTo(b.name);
  });
}

/// 15.1 → "15.1", 10.0 → "10" (웹 숫자 표기와 같게)
String _km(double v) => v == v.roundToDouble() ? '${v.toInt()}' : '$v';

/// 카드 · 말풍선의 한 줄. 오일장은 "장날 2 · 7일 · 오늘 열려요", 올레길은 "15.1km · 4~5시간 · 시점 → 종점", 나머지는 소개 한 줄
String placeLine(LocalPlace place, String today) {
  final days = place.marketDays;
  if (days != null) {
    final next = marketDayLabel(placeNextMarketDay(place, today), today);
    final text = '장날 ${marketDaysText(days)}';
    return next.isEmpty ? text : '$text · $next';
  }
  final c = place.course;
  if (c != null) {
    // 원본에 도착지가 빈 코스(18-2)가 있어 그때는 출발지만
    final way = c.end.isEmpty ? c.start : '${c.start} → ${c.end}';
    return '${_km(c.distanceKm)}km · ${c.hours} · $way';
  }
  return place.summary;
}

/// 지도 핀. 색은 칸 색(PinMark 가 section 으로 고름), 오늘 서는 장은 크게 · 맨 위에 그려지게 뒤로 보냅니다.
List<FestivalPin> localPins(List<LocalPlace> places, String today) {
  final pins = [
    for (final p in places)
      FestivalPin(
        id: p.id,
        name: p.name,
        place: p.address.isEmpty ? p.region : p.address,
        lat: p.lat,
        lng: p.lng,
        period: placeLine(p, today),
        label: null,
        square: false,
        icon: p.icon,
        genre: FestivalGenre.nature, // 쓰지 않음(색은 section 이 정함)
        status: PinStatus.always,
        links: [PinLink('자세히 보기', localId: p.id)],
        section: p.section,
        big: isOpenToday(p, today),
      ),
  ];
  // 큰 핀(오늘 서는 장)을 뒤로: 뒤에 그린 것이 위에 옵니다. sort 는 순서를 지키지 않을 수 있어 둘로 나눠 붙입니다.
  return [...pins.where((p) => !p.big), ...pins.where((p) => p.big)];
}

/// 칸 안의 작은 거르개 하나: 칩 이름과 맞는지 가리는 규칙
class PlaceFilter {
  final String key;
  final String label;
  final bool Function(LocalPlace place) match;
  const PlaceFilter(this.key, this.label, this.match);
}

/// 향토음식 메뉴 묶음. 국은 "고기국수"까지 걸리지 않게 「국」 뒤에 「수」가 오지 않는 것만
final _menuGroups = {
  '갈치': RegExp('갈치'),
  '고등어': RegExp('고등어'),
  '국': RegExp('국(?!수)'),
  '물회': RegExp('물회'),
  '고기': RegExp('고기|돼지'),
};

/// 칸마다 거르개(맨 앞 「전체」는 화면이 붙임). 거르개가 없는 칸은 빈 목록. 웹 SECTION_FILTERS 와 같은 키 · 이름.
final Map<LocalSection, List<PlaceFilter>> sectionFilters = {
  LocalSection.market: const [],
  // 걷기 부담은 서버가 비고(땅에서 꼭대기까지 높이)로 나눈 것: 50m 이하 · 150m 이하 · 그보다 높음
  LocalSection.oreum: [
    for (final effort in ['가볍게', '보통', '땀 좀 나요']) PlaceFilter(effort, effort, (p) => p.oreum?.effort == effort),
  ],
  // 붐빔 정도는 서버가 지난해 이용객 수로 나눈 것(5만 명 미만 = 한적해요)
  LocalSection.beach: [PlaceFilter('quiet', '한적한 곳', (p) => p.beach?.crowd == '한적해요')],
  LocalSection.olle: [
    PlaceFilter('short', '짧은 길(10km 이하)', (p) => p.course != null && p.course!.distanceKm <= 10),
    PlaceFilter('island', '섬 코스', (p) => p.course?.island == true), // 우도 · 가파도 · 추자도
  ],
  // 대표 메뉴 글이 가게마다 제각각("고등어(구이·조림)", "갈치조림")이라 낱말 묶음으로 거릅니다
  LocalSection.food: [
    for (final MapEntry(key: label, value: test) in _menuGroups.entries)
      PlaceFilter(label, label, (p) => (p.menus ?? const []).any(test.hasMatch)),
  ],
  // 해녀 · 4·3 은 처음에는 칸 대신 이 안의 거르개로 둡니다(기획 7절). 서버 태그를 그대로 씀
  LocalSection.myth: [
    PlaceFilter('신화', '신화', (p) => p.tags.contains('신화')),
    PlaceFilter('해녀', '해녀', (p) => p.tags.contains('해녀')),
    PlaceFilter('4·3', '4·3', (p) => p.tags.contains('4·3')),
    PlaceFilter('무료', '무료 관람', (p) => p.tags.contains('무료')),
  ],
};

/// 고른 거르개로 거르기. key 가 null 이거나 그 칸에 없는 거르개면 그대로
List<LocalPlace> applyFilter(List<LocalPlace> places, LocalSection section, String? key) {
  final filter = sectionFilters[section]!.where((f) => f.key == key).firstOrNull;
  return filter == null ? places : places.where(filter.match).toList();
}

/// 해수욕 철(6~8월)인지. 개장 기간은 해마다 공고로 바뀌어 데이터에 없으므로 달로만 봅니다.
bool isBeachSeason(String today) {
  final month = int.parse(today.substring(5, 7));
  return month >= 6 && month <= 8;
}
