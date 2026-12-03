// 특별한 제주(오일장 · 오름 · 해수욕장 · 올레길 · 향토음식 · 신화와 박물관) 한 곳의 모양.
// docs/api.md 의 LocalPlace 와 같습니다(웹 web/src/lib/api.ts 의 LocalPlace).
import 'festival.dart' show InfoItem;

/// 여섯 칸. 칩 순서도 이 순서입니다(날마다 달라지는 오일장을 맨 앞에). 이름은 서버의 section 글자와 같습니다.
enum LocalSection {
  market,
  oreum,
  beach,
  olle,
  food,
  myth;

  /// 서버 글자 → 칸. 모르는 글자면 null(서버가 칸을 더해도 앱이 죽지 않게 그 곳은 건너뜁니다).
  static LocalSection? parse(String? value) {
    for (final s in values) {
      if (s.name == value) return s;
    }
    return null;
  }
}

/// 올레길 코스: 번호 · 거리 · 걸리는 시간 · 시점 → 종점 · 섬 코스(우도 · 가파도 · 추자도)인지
class OlleCourse {
  final String number;
  final double distanceKm;
  final String hours;
  final String start;
  final String end; // 원본에 도착지가 빈 코스(18-2)가 있어 빈 글자일 수 있음
  final bool island;
  const OlleCourse({
    required this.number,
    required this.distanceKm,
    required this.hours,
    required this.start,
    required this.end,
    required this.island,
  });

  factory OlleCourse.fromJson(Map<String, dynamic> j) => OlleCourse(
    number: '${j['number']}',
    distanceKm: (j['distance_km'] as num).toDouble(),
    hours: j['hours'] as String? ?? '',
    start: j['start'] as String? ?? '',
    end: j['end'] as String? ?? '',
    island: j['island'] as bool? ?? false,
  );
}

/// 오름: 비고(땅에서 꼭대기까지) · 해발 · 걷기 부담(가볍게 · 보통 · 땀 좀 나요) · 주차장 · 화장실(서귀포만 앎, 모르면 null)
class OreumInfo {
  final double? relativeM;
  final double? altitudeM;
  final String effort;
  final bool? parking;
  final bool? toilet;
  const OreumInfo({this.relativeM, this.altitudeM, required this.effort, this.parking, this.toilet});

  factory OreumInfo.fromJson(Map<String, dynamic> j) => OreumInfo(
    relativeM: (j['relative_m'] as num?)?.toDouble(),
    altitudeM: (j['altitude_m'] as num?)?.toDouble(),
    effort: j['effort'] as String? ?? '',
    parking: j['parking'] as bool?,
    toilet: j['toilet'] as bool?,
  );
}

/// 해수욕장: 백사장 길이 · 샤워장 · 주차 대수 · 지난해 이용객 · 붐빔 정도(한적해요 · 보통 · 붐벼요)
class BeachInfo {
  final double? sandM;
  final bool? shower;
  final int? parking;
  final int? visitorsLastYear;
  final String crowd;
  const BeachInfo({this.sandM, this.shower, this.parking, this.visitorsLastYear, required this.crowd});

  factory BeachInfo.fromJson(Map<String, dynamic> j) => BeachInfo(
    sandM: (j['sand_m'] as num?)?.toDouble(),
    shower: j['shower'] as bool?,
    parking: (j['parking'] as num?)?.toInt(),
    visitorsLastYear: (j['visitors_last_year'] as num?)?.toInt(),
    crowd: j['crowd'] as String? ?? '',
  );
}

/// 늘 그 자리에 있는 제주다운 곳 한 곳. 칸에 해당하지 않는 필드는 null 입니다.
class LocalPlace {
  final String id;
  final LocalSection section;
  final String icon; // store · mountain · waves · footprints · soup · landmark
  final String name;
  final String region;
  final String address;
  final double lat;
  final double lng;
  final String summary;
  final List<String> tags;
  final List<InfoItem> info; // 상세 표의 줄(칸마다 다름)
  final String? homepage;
  final String source;
  final List<int>? marketDays; // 오일장 장날 끝자리 [2, 7]
  final String? nextMarketDay; // 서버가 센 다음 장날. 화면은 오늘로 다시 셉니다(logic/market_day.dart)
  final OlleCourse? course;
  final OreumInfo? oreum;
  final BeachInfo? beach;
  final List<String>? menus;

  const LocalPlace({
    required this.id,
    required this.section,
    required this.icon,
    required this.name,
    required this.region,
    required this.address,
    required this.lat,
    required this.lng,
    required this.summary,
    this.tags = const [],
    this.info = const [],
    this.homepage,
    this.source = '',
    this.marketDays,
    this.nextMarketDay,
    this.course,
    this.oreum,
    this.beach,
    this.menus,
  });

  /// 서버 JSON → LocalPlace. 모르는 칸이면 null.
  static LocalPlace? fromJson(Map<String, dynamic> j) {
    final section = LocalSection.parse(j['section'] as String?);
    if (section == null) return null;
    List<String> strings(Object? v) => [for (final x in (v as List?) ?? const []) '$x'];
    return LocalPlace(
      id: j['id'] as String,
      section: section,
      icon: j['icon'] as String? ?? '',
      name: j['name'] as String? ?? '',
      region: j['region'] as String? ?? '',
      address: j['address'] as String? ?? '',
      lat: (j['lat'] as num).toDouble(),
      lng: (j['lng'] as num).toDouble(),
      summary: j['summary'] as String? ?? '',
      tags: strings(j['tags']),
      info: [for (final i in (j['info'] as List?) ?? const []) InfoItem('${(i as Map)['label']}', '${i['value']}')],
      homepage: j['homepage'] as String?,
      source: j['source'] as String? ?? '',
      marketDays: (j['market_days'] as List?)?.map((d) => (d as num).toInt()).toList(),
      nextMarketDay: j['next_market_day'] as String?,
      course: j['course'] == null ? null : OlleCourse.fromJson(j['course'] as Map<String, dynamic>),
      oreum: j['oreum'] == null ? null : OreumInfo.fromJson(j['oreum'] as Map<String, dynamic>),
      beach: j['beach'] == null ? null : BeachInfo.fromJson(j['beach'] as Map<String, dynamic>),
      menus: j['menus'] == null ? null : strings(j['menus']),
    );
  }
}
