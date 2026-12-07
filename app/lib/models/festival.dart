// 제주 문화생활(축제 · 팝업 · 전시 · 공연 · 스포츠) 한 곳의 모양. docs/api.md 의 Festival · FestivalDetail 과 같습니다.
// 웹의 web/src/lib/api.ts(toFestival) · festivals.ts(Festival) 를 옮겼습니다.

/// 분야. 서버의 kind 글자와 같습니다.
enum FestivalKind {
  festival, // 해마다 열리는 축제
  popup, // 한 번만 열리는 팝업
  exhibition, // 전시
  performance, // 공연
  sport, // 스포츠 대회(축제처럼 해마다 열림)
  space; // 문화공간(서점 · 도서관 · 복합문화공간). 기간 없이 늘 열려 있는 곳

  /// 서버 글자 → 분야. 모르는 글자면 null.
  static FestivalKind? parse(String? value) {
    for (final kind in values) {
      if (kind.name == value) return kind;
    }
    return null;
  }
}

/// 문화생활 탭의 상태 칩: 진행 중 · 곧 시작 · 지난. 이름이 서버의 status 글자와 같습니다(docs/api.md GET /festivals).
enum FestivalStatus { now, soon, past }

/// "분야별로 보기"의 칸. 서버의 genre 글자와 같습니다(docs/api.md · api/services/genre.py).
/// kind 는 "기간을 어떻게 읽는지"(해마다 · 한 번), genre 는 "무엇을 하러 가는지"입니다.
enum FestivalGenre {
  art, // 전시·예술
  music, // 공연·음악
  film, // 영화·영상
  festival, // 축제·행사
  hobby, // 체험·취미
  space, // 문화공간
  nature, // 자연·야외
  heritage, // 전통·역사
  popup; // 팝업

  static FestivalGenre? parse(String? value) {
    for (final genre in values) {
      if (genre.name == value) return genre;
    }
    return null;
  }

  /// genre 를 주지 않는 예전 서버일 때 kind 로 정합니다(서버의 KIND_GENRE 와 같음).
  static FestivalGenre fromKind(FestivalKind kind) => switch (kind) {
        FestivalKind.exhibition => art,
        FestivalKind.performance => music,
        FestivalKind.festival => festival,
        FestivalKind.sport => nature,
        FestivalKind.popup => popup,
        FestivalKind.space => space,
      };
}

/// 기간. 날짜는 "2026-12-05" 처럼 적습니다(글자 그대로 크기 비교가 됩니다).
class DateRange {
  final String start;
  final String end;
  const DateRange(this.start, this.end);

  static DateRange? fromJson(Object? json) {
    if (json is! Map) return null;
    return DateRange(json['start'] as String, json['end'] as String);
  }
}

/// 카드 사진(Wikimedia CC0 사진 또는 공공데이터 포스터). 출처(page)와 라이선스를 함께 보여 줍니다.
class FestivalImage {
  final String src;
  final String alt;
  final String license;
  final String? page;
  const FestivalImage({required this.src, required this.alt, required this.license, this.page});

  static FestivalImage? fromJson(Object? json) {
    if (json is! Map) return null;
    return FestivalImage(
      src: json['src'] as String,
      alt: (json['alt'] ?? '') as String,
      license: (json['license'] ?? '') as String,
      page: json['page'] as String?,
    );
  }
}

class Festival {
  final String id;
  final FestivalKind kind;

  /// 분야별로 보기 칸. 서버가 주지 않으면(예전 서버 · 테스트) kind 로 정합니다.
  FestivalGenre get genre => _genre ?? FestivalGenre.fromKind(kind);
  final FestivalGenre? _genre;
  final String icon; // 지도 핀 · 카드 그림 이름(widgets/festival_icons.dart)
  final String name;
  final String region; // 제주시 · 서귀포시
  final String place;
  final double lat;
  final double lng;

  /// 열리는 달(1~12). 해를 넘기면 [12, 1]. 서버가 기간에서 계산해 줍니다.
  final List<int> months;

  /// 팝업 · 전시 · 공연만 있음. 없으면 해마다 열리는 축제(또는 스포츠)입니다.
  final DateRange? dates;

  /// 축제 · 스포츠만 있음. 공공데이터에 적힌 올해 개최 기간.
  final DateRange? lastHeld;
  final String? homepage;
  final String summary;
  final List<String> highlights;
  final List<String> tags;
  final FestivalImage? image;

  /// 실내 true · 야외 false · 모름 null. 비 오는 날 실내 추천에 씁니다.
  final bool? indoor;

  const Festival({
    required this.id,
    required this.kind,
    FestivalGenre? genre,
    required this.icon,
    required this.name,
    required this.region,
    required this.place,
    required this.lat,
    required this.lng,
    required this.months,
    this.dates,
    this.lastHeld,
    this.homepage,
    this.summary = '',
    this.highlights = const [],
    this.tags = const [],
    this.image,
    this.indoor,
  }) : _genre = genre;

  factory Festival.fromJson(Map<String, dynamic> json) {
    // 서버가 새 분야를 더해도 앱이 죽지 않게, 모르는 분야는 축제로 봅니다.
    final kind = FestivalKind.parse(json['kind'] as String?) ?? FestivalKind.festival;
    return Festival(
        id: json['id'] as String,
        kind: kind,
        genre: FestivalGenre.parse(json['genre'] as String?),
        icon: (json['icon'] ?? '') as String,
        name: json['name'] as String,
        region: (json['region'] ?? '') as String,
        place: (json['place'] ?? '') as String,
        lat: (json['lat'] as num).toDouble(),
        lng: (json['lng'] as num).toDouble(),
        months: [for (final m in json['months'] as List) (m as num).toInt()],
        dates: DateRange.fromJson(json['dates']),
        lastHeld: DateRange.fromJson(json['last_held']),
        homepage: json['homepage'] as String?,
        summary: (json['summary'] ?? '') as String,
        highlights: [for (final h in (json['highlights'] as List? ?? const [])) h as String],
        tags: [for (final t in (json['tags'] as List? ?? const [])) t as String],
        image: FestivalImage.fromJson(json['image']),
        indoor: json['indoor'] as bool?,
      );
  }
}

/// 상세의 공식 정보 표 한 줄(기간 · 시간 · 요금 …)
class InfoItem {
  final String label;
  final String value;
  const InfoItem(this.label, this.value);
}

/// 공식 누리집에서 확인한 장소 안내
class VenueGuide {
  final String name;
  final String address;
  final List<String> notes;
  final String page;
  const VenueGuide({required this.name, required this.address, required this.notes, required this.page});
}

/// GET /festivals/{id} — 목록의 한 곳 + 공식 정보 표 · 데이터 꿀팁 · 장소 안내
class FestivalDetail {
  final Festival festival;
  final List<InfoItem> info;
  final List<String> tips;
  final VenueGuide? venue;
  const FestivalDetail({required this.festival, required this.info, required this.tips, this.venue});

  factory FestivalDetail.fromJson(Map<String, dynamic> json) {
    final venue = json['venue'];
    return FestivalDetail(
      festival: Festival.fromJson(json),
      info: [
        for (final i in (json['info'] as List? ?? const []))
          InfoItem((i as Map)['label'] as String, i['value'] as String),
      ],
      tips: [for (final t in (json['tips'] as List? ?? const [])) t as String],
      venue: venue is Map
          ? VenueGuide(
              name: venue['name'] as String,
              address: (venue['address'] ?? '') as String,
              notes: [for (final n in (venue['notes'] as List? ?? const [])) n as String],
              page: (venue['page'] ?? '') as String,
            )
          : null,
    );
  }
}

/// GET /festivals/{id}/ai-tips — AI 가 공식 정보만으로 만든 참고용 팁(방문 후기가 아님)
class AiTips {
  final List<String> tips;
  final String status; // ok · cached · unavailable
  const AiTips({required this.tips, required this.status});

  factory AiTips.fromJson(Map<String, dynamic> json) => AiTips(
        tips: [for (final t in (json['tips'] as List? ?? const [])) t as String],
        status: (json['status'] ?? 'unavailable') as String,
      );
}
