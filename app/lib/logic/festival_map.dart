// "제주 문화생활 지도"(첫 화면)에 쓰는 계산. 지도 그리기(flutter_map)와 떼어 두어 화면 없이 테스트합니다.
// 웹 web/src/lib/festivalMap.ts 와 같은 규칙입니다.
import '../models/festival.dart';
import '../models/local_place.dart';
import 'festivals.dart';

/// 핀 색을 정하는 시기: 이번 달 · 다음 달 · 그 뒤, 그리고 늘 열린 문화공간(서점 · 도서관 …)
enum PinStatus { now, soon, later, always }

/// 핀 말풍선의 이동 버튼: 상세(festivalId) · 분야 목록(genre) · 특별한 제주 상세(localId) 중 하나
class PinLink {
  final String label;
  final String? festivalId;
  final FestivalGenre? genre;
  final String? localId;
  const PinLink(this.label, {this.festivalId, this.genre, this.localId});
}

class FestivalPin {
  final String id;
  final String name;
  final String place;
  final double lat;
  final double lng;
  final String period; // "3 ~ 4월" · "12.5 ~ 12.25" · 공연장 핀은 "전시 3 · 공연 12"
  final String? label; // 말풍선 이름 위 작은 글("기간 한정 팝업" 등). 축제는 null
  final bool square; // 축제는 동그라미, 날짜가 정해진 것(팝업 · 전시 · 공연)은 둥근 네모
  final String icon;
  final FestivalGenre genre; // 핀 색을 정하는 분야(AppColors.genre)
  final PinStatus status;
  final List<PinLink> links;

  /// 특별한 제주 핀이면 그 칸(색을 분야 대신 칸 색으로). 문화생활 핀은 null
  final LocalSection? section;

  /// 크게 그릴지(오늘 서는 오일장). 문화생활 핀은 시기(이번 달)로 크기를 정합니다.
  final bool big;

  const FestivalPin({
    required this.id,
    required this.name,
    required this.place,
    required this.lat,
    required this.lng,
    required this.period,
    required this.label,
    required this.square,
    required this.icon,
    required this.genre,
    required this.status,
    required this.links,
    this.section,
    this.big = false,
  });
}

/// OpenStreetMap 에서 그 위치를 여는 주소(상세 화면의 "지도에서 보기")
String osmUrl(double lat, double lng) => 'https://www.openstreetmap.org/?mlat=$lat&mlon=$lng#map=17/$lat/$lng';

PinStatus pinStatus(Festival f, int currentMonth) {
  // 문화공간은 1 ~ 12월 모두 열려 "이번 달"로 셈하면 행사와 섞이므로 따로 색을 둡니다.
  if (f.kind == FestivalKind.space) return PinStatus.always;
  final left = monthsUntil(f, currentMonth);
  if (left == 0) return PinStatus.now;
  if (left == 1) return PinStatus.soon;
  return PinStatus.later;
}

// 전시 · 공연은 한 건물(제주문예회관 등)에서 수십 건이 열려 핀이 한 점에 겹칩니다.
// 그래서 같은 좌표의 전시 · 공연을 "공연장 핀" 하나로 묶고, 말풍선에 분야별 개수를 보여 줍니다.
const _venueKinds = [FestivalKind.exhibition, FestivalKind.performance];

FestivalPin _singlePin(Festival f, PinStatus status) => FestivalPin(
  id: f.id,
  name: f.name,
  place: f.place,
  lat: f.lat,
  lng: f.lng,
  period: periodLabel(f),
  label: switch (f.kind) {
    FestivalKind.popup => '기간 한정 팝업',
    FestivalKind.space => '문화공간',
    _ => null,
  },
  square: isDated(f),
  icon: f.icon,
  genre: f.genre,
  status: status,
  links: [
    PinLink('자세히 보기', festivalId: f.id),
    PinLink('${genreLabel(f.genre)} 목록에서 보기', genre: f.genre),
  ],
);

/// 공연장 핀 이름: 행사 장소들의 앞부분 중 같은 낱말까지.
/// ["제주문예회관 대극장", "제주문예회관 제1전시실"] → "제주문예회관"
String venueName(List<String> places) {
  final words = [for (final p in places) p.split(' ')];
  final common = <String>[];
  for (var i = 0; i < words.first.length; i++) {
    final word = words.first[i];
    if (!words.every((w) => i < w.length && w[i] == word)) break;
    common.add(word);
  }
  return common.isEmpty ? places.first : common.join(' ');
}

/// 공연장 핀 색: 그곳 행사에 가장 많은 분야(같으면 먼저 나온 분야). 웹 lib/festivalMap.ts 의 mainGenre 와 같음.
FestivalGenre mainGenre(List<FestivalGenre> genres) {
  final counts = <FestivalGenre, int>{};
  for (final g in genres) {
    counts[g] = (counts[g] ?? 0) + 1;
  }
  return counts.entries.reduce((best, cur) => cur.value > best.value ? cur : best).key;
}

FestivalPin _venuePin(List<(Festival, PinStatus)> items) {
  final first = items.first.$1;
  int count(FestivalKind kind) => items.where((i) => i.$1.kind == kind).length;
  final kinds = _venueKinds.where((k) => count(k) > 0).toList();
  // 가장 이른 시기(now → soon → later)
  final best = PinStatus.values.firstWhere((s) => items.any((i) => i.$2 == s), orElse: () => PinStatus.later);
  return FestivalPin(
    id: 'venue-${first.lat}-${first.lng}',
    name: venueName([for (final i in items) i.$1.place]),
    place: first.region,
    lat: first.lat,
    lng: first.lng,
    period: kinds.map((k) => '${kindLabel(k)} ${count(k)}').join(' · '),
    label: '전시 · 공연장',
    square: true,
    icon: count(FestivalKind.performance) > 0 ? 'theater' : 'palette',
    genre: mainGenre([for (final i in items) i.$1.genre]),
    status: best,
    // 같은 공연장의 전시 중 일부는 「전통·역사」 등 다른 칸에 있어 개수는 적지 않고 칸 목록으로만 보냅니다.
    links: [
      for (final k in kinds)
        PinLink('${genreLabel(FestivalGenre.fromKind(k))} 목록에서 보기', genre: FestivalGenre.fromKind(k)),
    ],
  );
}

/// 문화생활 목록 → 지도 핀 목록. 끝난 것 · 먼 스포츠는 뺍니다.
/// 겹칠 때 이번 달 핀이 맨 위에 오도록 always(문화공간) → later → soon → now 순으로 돌려줍니다(뒤에 그린 것이 위).
List<FestivalPin> festivalPins(List<Festival> festivals, String today) {
  final pins = <FestivalPin>[];
  final venues = <String, List<(Festival, PinStatus)>>{};
  for (final f in festivals) {
    if (isEnded(f, today) || !isShownNow(f, today)) continue;
    final status = pinStatus(f, monthOf(today));
    if (_venueKinds.contains(f.kind)) {
      venues.putIfAbsent('${f.lat},${f.lng}', () => []).add((f, status));
    } else {
      pins.add(_singlePin(f, status));
    }
  }
  for (final items in venues.values) {
    pins.add(_venuePin(items));
  }
  const drawOrder = {PinStatus.always: 0, PinStatus.later: 1, PinStatus.soon: 2, PinStatus.now: 3};
  final order = {for (var i = 0; i < pins.length; i++) pins[i].id: i};
  pins.sort((a, b) {
    final diff = drawOrder[a.status]! - drawOrder[b.status]!;
    return diff != 0 ? diff : order[a.id]! - order[b.id]!;
  });
  return pins;
}

/// 시기별 핀 개수(범례에 씀)
Map<PinStatus, int> countByStatus(List<FestivalPin> pins) {
  final counts = {for (final s in PinStatus.values) s: 0};
  for (final pin in pins) {
    counts[pin.status] = counts[pin.status]! + 1;
  }
  return counts;
}
