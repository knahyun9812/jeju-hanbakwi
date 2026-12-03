// 테스트가 함께 쓰는 가짜 자료와 가짜 서버.
import 'package:jeju_hanbakwi/api/api_client.dart';
import 'package:jeju_hanbakwi/controllers/favorites_controller.dart';
import 'package:jeju_hanbakwi/controllers/plans_controller.dart';
import 'package:jeju_hanbakwi/controllers/visited_controller.dart';
import 'package:jeju_hanbakwi/logic/visited.dart';
import 'package:jeju_hanbakwi/models/festival.dart';
import 'package:jeju_hanbakwi/models/local_place.dart';
import 'package:jeju_hanbakwi/models/weather.dart';

/// 테스트용 문화생활 한 곳. 기간(dates)이 있으면 팝업, 없으면 축제가 기본입니다.
Festival make(
  String id,
  List<int> months, {
  FestivalKind? kind,
  FestivalGenre? genre,
  DateRange? dates,
  DateRange? lastHeld,
  String region = '제주시',
  String place = '',
  double lat = 33.4,
  double lng = 126.5,
  String icon = 'fish',
  List<String> highlights = const [],
  List<String> tags = const [],
  FestivalImage? image,
  bool? indoor,
  String? name,
}) => Festival(
  id: id,
  kind: kind ?? (dates != null ? FestivalKind.popup : FestivalKind.festival),
  genre: genre,
  icon: icon,
  name: name ?? '$id 축제',
  region: region,
  place: place,
  lat: lat,
  lng: lng,
  months: months,
  dates: dates,
  lastHeld: lastHeld,
  highlights: highlights,
  tags: tags,
  image: image,
  indoor: indoor,
);

/// 서버가 주는 모양(docs/api.md 의 Festival) 그대로의 JSON
Map<String, dynamic> festivalJson({
  String id = 'canola',
  String kind = 'festival',
  String? genre,
  String name = '서귀포 유채꽃축제',
  Map<String, String>? dates,
  Map<String, String>? lastHeld = const {'start': '2026-04-04', 'end': '2026-04-05'},
  List<int> months = const [4],
  bool? indoor = false,
  Map<String, dynamic>? image,
}) => {
  'id': id,
  'kind': kind,
  if (genre != null) 'genre': genre,
  'icon': 'flower',
  'name': name,
  'region': '서귀포시',
  'place': '표선면 가시리 조랑말체험공원 일대',
  'lat': 33.38309593,
  'lng': 126.7362847,
  'months': months,
  'dates': dates,
  'last_held': lastHeld,
  'homepage': 'https://www.sgpcanola.com/',
  'summary': '한 줄 소개',
  'highlights': ['유채꽃 광장 야간 개장', '유채 RUN'],
  'tags': ['꽃'],
  'source': '공공데이터',
  'indoor': indoor,
  'image': image,
};

Map<String, dynamic> weatherJson({bool rainy = false, String today = '2026-12-02'}) => {
  'rainy_today': rainy,
  'message': rainy ? '오늘 제주는 비 소식이 있어요.' : '오늘 제주는 맑아요.',
  'areas': [
    {
      'area': '제주시',
      'days': [
        {
          'date': today,
          'label': rainy ? '비' : '맑음',
          'icon': rainy ? 'rain' : 'sun',
          'temp_min': 7.6,
          'temp_max': 12.4,
          'rain_prob': rainy ? 90 : 5,
        },
      ],
    },
  ],
};

/// 서버가 주는 모양(docs/api.md 의 LocalPlace) 그대로의 JSON. 칸에 맞는 필드만 넘겨 쓰세요.
Map<String, dynamic> localJson({
  String id = 'market-jeju-city',
  String section = 'market',
  String name = '제주시민속오일시장',
  String summary = '2 · 7일에 서는 제주에서 가장 큰 오일장',
  List<String> tags = const ['주차장'],
  List<int>? marketDays,
  String? nextMarketDay,
  Map<String, dynamic>? course,
  Map<String, dynamic>? oreum,
  Map<String, dynamic>? beach,
  List<String>? menus,
  double lat = 33.497,
  double lng = 126.475,
}) => {
  'id': id,
  'section': section,
  'icon': 'store',
  'name': name,
  'region': '제주시',
  'address': '제주특별자치도 제주시 오일장서길 26',
  'lat': lat,
  'lng': lng,
  'summary': summary,
  'tags': tags,
  'info': [
    {'label': '장날', 'value': '2 · 7일'},
  ],
  'homepage': null,
  'source': '공공데이터',
  'market_days': marketDays,
  'next_market_day': nextMarketDay,
  'course': course,
  'oreum': oreum,
  'beach': beach,
  'menus': menus,
};

/// 테스트용 특별한 제주 한 곳(JSON 을 거쳐 서버 모양과 똑같이 만듭니다)
LocalPlace local(
  String id,
  String section, {
  String? name,
  List<String> tags = const [],
  List<int>? marketDays,
  Map<String, dynamic>? course,
  Map<String, dynamic>? oreum,
  Map<String, dynamic>? beach,
  List<String>? menus,
  String summary = '소개 한 줄',
}) => LocalPlace.fromJson(
  localJson(
    id: id,
    section: section,
    name: name ?? id,
    summary: summary,
    tags: tags,
    marketDays: marketDays,
    course: course,
    oreum: oreum,
    beach: beach,
    menus: menus,
  ),
)!;

/// 서버 없이 화면 · 컨트롤러를 시험하는 가짜 ApiClient. 불린 횟수를 기록합니다.
class FakeApi extends ApiClient {
  FakeApi({
    this.festivals = const [],
    this.rainy = false,
    this.failFestivals = false,
    this.failWeather = false,
    this.locals = const [],
    this.failLocals = false,
  }) : super(baseUrl: 'http://fake');

  /// 특별한 제주(GET /local)
  List<LocalPlace> locals;
  bool failLocals;
  int localCalls = 0;

  @override
  Future<List<LocalPlace>> getLocalPlaces({LocalSection? section}) async {
    localCalls++;
    if (failLocals) throw const ApiException('서버에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.');
    return [
      for (final p in locals)
        if (section == null || p.section == section) p,
    ];
  }

  @override
  Future<LocalPlace> getLocalPlace(String id) async {
    if (failLocals) throw const ApiException('서버에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.');
    final p = locals.where((p) => p.id == id).firstOrNull;
    if (p == null) throw const ApiException('그런 곳이 없어요', statusCode: 404);
    return p;
  }

  List<Festival> festivals;
  bool rainy;
  bool failFestivals;
  bool failWeather;
  int festivalCalls = 0;

  @override
  Future<List<Festival>> getFestivals() async {
    festivalCalls++;
    if (failFestivals) throw const ApiException('서버에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.');
    return festivals;
  }

  /// 상세: festivals 안에 있는 id 면 공식 정보 · 꿀팁을 붙여 돌려주고, 없으면 404
  bool failDetail = false;
  AiTips aiTips = const AiTips(tips: ['일찍 가면 한적해요.'], status: 'cached');
  bool failAi = false;

  @override
  Future<FestivalDetail> getFestivalDetail(String id) async {
    if (failDetail) throw const ApiException('서버에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.');
    final f = festivals.where((f) => f.id == id).firstOrNull;
    if (f == null) throw const ApiException('그런 행사가 없어요', statusCode: 404);
    return FestivalDetail(
      festival: f,
      info: const [InfoItem('기간', '2026년 12.1 ~ 12.20'), InfoItem('요금', '무료')],
      tips: const ['무료로 볼 수 있어요.'],
      venue: const VenueGuide(name: '제주문예회관', address: '제주시 동광로 69', notes: ['버스: 문예회관 정류장'], page: 'https://x'),
    );
  }

  @override
  Future<AiTips> getAiTips(String id) async {
    if (failAi) throw const ApiException('문제가 생겼어요.', statusCode: 500);
    return aiTips;
  }

  @override
  Future<Weather> getWeather() async {
    if (failWeather) throw const ApiException('지금은 이 기능을 쓸 수 없어요.', statusCode: 503);
    return Weather.fromJson(weatherJson(rainy: rainy));
  }
}

/// 테스트용 즐겨찾기 저장소(휴대폰 대신 메모리). fail 이면 읽기에서 오류.
class MemoryFavoritesStorage implements FavoritesStorage {
  MemoryFavoritesStorage([List<String> initial = const [], this.fail = false]) : saved = [...initial];
  List<String> saved;
  final bool fail;

  @override
  Future<List<String>> load() async {
    if (fail) throw Exception('저장소 오류');
    return saved;
  }

  @override
  Future<void> save(List<String> ids) async => saved = [...ids];
}

/// 테스트용 다녀온 곳 저장소(휴대폰 대신 메모리)
class MemoryVisitedStorage implements VisitedStorage {
  MemoryVisitedStorage([List<Visit> initial = const []]) : saved = [...initial];
  List<Visit> saved;

  @override
  Future<List<Visit>> load() async => saved;

  @override
  Future<void> save(List<Visit> visits) async => saved = [...visits];
}

/// 테스트용 갈 날 저장소(휴대폰 대신 메모리)
class MemoryPlansStorage implements PlansStorage {
  MemoryPlansStorage([Map<String, String> initial = const {}]) : saved = {...initial};
  Map<String, String> saved;

  @override
  Future<Map<String, String>> load() async => saved;

  @override
  Future<void> save(Map<String, String> plans) async => saved = {...plans};
}
