// 테스트가 함께 쓰는 가짜 자료와 가짜 서버.
import 'package:jeju_hanbakwi/api/api_client.dart';
import 'package:jeju_hanbakwi/controllers/favorites_controller.dart';
import 'package:jeju_hanbakwi/controllers/plans_controller.dart';
import 'package:jeju_hanbakwi/controllers/visited_controller.dart';
import 'package:jeju_hanbakwi/logic/local_places.dart';
import 'package:jeju_hanbakwi/logic/paging.dart';
import 'package:jeju_hanbakwi/logic/visited.dart';
import 'package:jeju_hanbakwi/models/festival.dart';
import 'package:jeju_hanbakwi/models/local_place.dart';
import 'package:jeju_hanbakwi/models/review.dart';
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
  Future<List<LocalPlace>> getLocalPlaces() async {
    localCalls++;
    if (failLocals) throw const ApiException('서버에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.');
    return locals;
  }

  /// 나눠 받기 요청 기록: 'section=oreum&filter=보통&cursor=20' 처럼(처음엔 cursor 없음)
  final pageRequests = <String>[];

  /// 서버의 오늘(오일장 줄 세우기). 화면 테스트의 시계와 같은 날
  String serverToday = '2026-12-02';

  /// true 면 cursor 가 있는 요청(「더 보기」)만 실패
  bool failMore = false;

  /// 서버처럼 자릅니다(pageSize 개씩, 마지막은 nextCursor null)
  Page<T> _slice<T>(List<T> all, int? cursor) {
    final start = cursor ?? 0;
    final end = (start + pageSize).clamp(0, all.length);
    return Page(items: all.sublist(start.clamp(0, all.length), end), nextCursor: end < all.length ? end : null, total: all.length);
  }

  void _record(String query, int? cursor) {
    pageRequests.add(cursor == null ? query : '$query&cursor=$cursor');
    if (failLocals || failFestivals) throw const ApiException('서버에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.');
    if (failMore && cursor != null) throw const ApiException('서버에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.');
  }

  @override
  Future<Page<LocalPlace>> getLocalPage({required LocalSection section, String? filter, int? cursor}) async {
    _record('section=${section.name}&filter=${filter ?? ''}', cursor);
    final inSection = [
      for (final p in locals)
        if (p.section == section) p,
    ];
    final found = applyFilter(inSection, section, filter);
    // 서버처럼 오일장은 다음 장날 순(테스트 시계와 같은 날로)
    return _slice(section == LocalSection.market ? sortMarkets(found, serverToday) : found, cursor);
  }

  @override
  Future<FestivalPage> getFestivalPage({FestivalGenre? genre, FestivalStatus? status, int? cursor}) async {
    festivalCalls++;
    // 상태로 거르는 일은 서버 몫이라(날짜 규칙) 가짜는 어떤 칩을 불렀는지만 적어 둡니다.
    _record('genre=${genre?.name ?? ''}${status == null ? '' : '&status=${status.name}'}', cursor);
    final page = _slice([
      for (final f in festivals)
        if (genre == null || f.genre == genre) f,
    ], cursor);
    return FestivalPage(items: page.items, nextCursor: page.nextCursor, total: page.total, counts: statusCounts);
  }

  /// 서버가 주는 칩 개수(테스트에서 정해 넣음, 없으면 null)
  Map<FestivalStatus, int>? statusCounts;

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

  // ---- 후기: 메모리에 두고 서버처럼 굴게 합니다(토큰 'tok' 이 내 글) ----
  List<Review> reviews = [];
  bool failReviews = false;
  int reviewCalls = 0;

  /// 목록만 실패시킬 오류(DB 꺼짐 503 등). 감정 · 태그 목록은 그대로 옵니다.
  ApiException? reviewListError;
  int _nextReview = 100;

  /// 다음 쓰기 · 고치기에서 한 번 던질 오류(금칙어 400 등)
  ApiException? nextWriteError;
  final reported = <int>[];

  @override
  Future<ReviewOptions> getReviewOptions() async {
    if (failReviews) throw const ApiException('서버에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.');
    return ReviewOptions.fromJson(reviewOptionsJson);
  }

  /// 후기 목록 요청의 cursor 기록(처음은 null)
  final reviewCursors = <int?>[];

  @override
  Future<ReviewList> getReviews(ReviewKind kind, String placeId, {String? token, int? cursor}) async {
    reviewCalls++;
    reviewCursors.add(cursor);
    if (failReviews) throw const ApiException('서버에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.');
    if (reviewListError != null) throw reviewListError!;
    if (failMore && cursor != null) throw const ApiException('서버에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.');
    final items = [
      for (final r in reviews)
        Review(
          id: r.id,
          body: r.body,
          emotion: r.emotion,
          tags: r.tags,
          author: r.author,
          createdAt: r.createdAt,
          edited: r.edited,
          mine: token == 'tok' && r.author == 'to**',
        ),
    ];
    final emotions = <String, int>{};
    final tags = <String, int>{};
    for (final r in items) {
      if (r.emotion != null) emotions[r.emotion!] = (emotions[r.emotion!] ?? 0) + 1;
      for (final t in r.tags) {
        tags[t] = (tags[t] ?? 0) + 1;
      }
    }
    final page = _slice([...items.where((r) => r.mine), ...items.where((r) => !r.mine)], cursor); // 서버처럼 내 글 먼저
    return ReviewList(items: page.items, nextCursor: page.nextCursor, total: items.length, emotions: emotions, tags: tags);
  }

  void _throwWriteError() {
    final e = nextWriteError;
    nextWriteError = null;
    if (e != null) throw e;
  }

  @override
  Future<Review> createReview(
    ReviewKind kind,
    String placeId, {
    required String token,
    required String body,
    String? emotion,
    List<String> tags = const [],
  }) async {
    _throwWriteError();
    final r = Review(
      id: _nextReview++,
      body: body,
      emotion: emotion,
      tags: tags,
      author: 'to**',
      createdAt: '2026-12-02T03:00:00+00:00',
      mine: true,
    );
    reviews = [r, ...reviews];
    return r;
  }

  @override
  Future<Review> updateReview(
    int id, {
    required String token,
    required String body,
    String? emotion,
    List<String> tags = const [],
  }) async {
    _throwWriteError();
    final old = reviews.firstWhere((r) => r.id == id);
    final r = Review(
      id: id,
      body: body,
      emotion: emotion,
      tags: tags,
      author: old.author,
      createdAt: old.createdAt,
      mine: true,
      edited: true,
    );
    reviews = [for (final x in reviews) x.id == id ? r : x];
    return r;
  }

  @override
  Future<void> deleteReview(int id, {required String token}) async {
    reviews = [
      for (final x in reviews)
        if (x.id != id) x,
    ];
  }

  @override
  Future<bool> reportReview(int id, {required String token}) async {
    reported.add(id);
    return false;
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

/// 서버 GET /reviews/options 와 같은 모양(감정 2개 · 태그 2개로 줄임)
const reviewOptionsJson = <String, dynamic>{
  'emotions': [
    {'key': 'love', 'emoji': '😍', 'label': '좋아요'},
    {'key': 'calm', 'emoji': '😌', 'label': '편안해요'},
  ],
  'tags': [
    {'word': '지꺼지다', 'meaning': '기쁘다, 즐겁다'},
    {'word': '곱닥하다', 'meaning': '곱다, 예쁘다'},
  ],
  'max_length': 300,
  'max_tags': 5,
};

/// 서버가 주는 Review 모양 JSON
Map<String, dynamic> reviewJson({int id = 7, bool mine = false, String body = '유채꽃이 곱닥했어요'}) => {
  'id': id,
  'kind': 'festival',
  'place_id': 'canola',
  'body': body,
  'emotion': 'love',
  'tags': ['곱닥하다'],
  'author': 'ab**',
  'mine': mine,
  'created_at': '2026-12-07T03:00:00+00:00',
  'edited': false,
};

/// 남이 쓴 후기 하나(테스트용)
Review otherReview({
  int id = 1,
  String body = '바람이 좋아요',
  String? emotion = 'calm',
  List<String> tags = const ['곱닥하다'],
}) => Review(id: id, body: body, emotion: emotion, tags: tags, author: 'ab**', createdAt: '2026-12-01T03:00:00+00:00');
