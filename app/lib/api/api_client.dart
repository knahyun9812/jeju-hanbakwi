// 서버와 통하는 유일한 문: 화면과 컨트롤러는 http 를 직접 부르지 않고 여기 메서드만 씁니다.
// 새 서버 주소를 쓰려면 docs/api.md 를 먼저 고치고 이 파일에 메서드를 하나 더하세요.

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../logic/paging.dart';
import '../models/festival.dart';
import '../models/help.dart';
import '../models/local_place.dart';
import '../models/review.dart';
import '../models/weather.dart';

/// 서버가 돌려준 오류(또는 서버에 닿지 못한 상황)를 한국어 메시지로 담습니다.
class ApiException implements Exception {
  final String message;
  final int? statusCode; // 서버에 닿지 못했으면 null

  const ApiException(this.message, {this.statusCode});

  /// 없는 행사(404). 상세 화면이 "찾는 행사가 없어요"를 보여 줄 때 씁니다.
  bool get isNotFound => statusCode == 404;

  /// 로그인 토큰이 없거나 틀림(401). 도움말 AI 가 「다시 로그인」을 안내할 때 씁니다.
  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// 서버(FastAPI)와 통하는 **유일한 문**. docs/api.md 의 주소를 하나씩 메서드로 만들었습니다.
/// 서버 오류는 모두 한국어 메시지를 담은 [ApiException] 으로 바뀌어 나옵니다.
/// [client] 를 밖에서 넣을 수 있게 해 두면 테스트에서 가짜 서버를 꽂을 수 있습니다.
/// GET /festivals 한 묶음 + 칩마다 개수(서버가 status 만 빼고 셈). counts 가 없는 예전 서버면 null.
class FestivalPage extends Page<Festival> {
  const FestivalPage({required super.items, required super.nextCursor, required super.total, this.counts});
  final Map<FestivalStatus, int>? counts;
}

class ApiClient {
  final http.Client _client;
  final String baseUrl;

  ApiClient({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      baseUrl = baseUrl ?? Config.apiUrl;

  /// GET /festivals/all — 제주 문화생활 전체(지도 · 칸마다 개수 · 나만의 리스트). 거르기는 앱이 오늘 날짜로 합니다.
  Future<List<Festival>> getFestivals() async {
    final json = await _get('/festivals/all') as Map<String, dynamic>;
    return [for (final item in json['items'] as List) Festival.fromJson(item as Map<String, dynamic>)];
  }

  /// GET /festivals — 한 묶음(서버가 끝난 것을 빼고 곧 열리는 순으로 줄 세움, docs/api.md 「목록을 나눠 받기」).
  /// 처음엔 [cursor] 없이, 다음엔 받은 nextCursor 를 그대로 넣습니다. [genre] 는 매 묶음에 같이 보냅니다.
  /// [status] 가 null 이면 진행 중 + 곧 시작을 함께 받습니다(문화공간처럼 칩이 없을 때).
  Future<FestivalPage> getFestivalPage({FestivalGenre? genre, FestivalStatus? status, int? cursor}) async {
    final query = pageQuery({'genre': genre?.name, 'status': status?.name}, cursor: cursor, size: pageSize);
    final json = await _get('/festivals$query') as Map<String, dynamic>;
    final page = Page.fromJson(json, Festival.fromJson);
    final counts = json['counts'] as Map<String, dynamic>?;
    return FestivalPage(
      items: page.items,
      nextCursor: page.nextCursor,
      total: page.total,
      counts: counts == null ? null : {for (final s in FestivalStatus.values) s: (counts[s.name] as num? ?? 0).toInt()},
    );
  }

  /// GET /festivals/{id} — 공식 정보 표 · 데이터 꿀팁 · 장소 안내. 없으면 404 ApiException.
  Future<FestivalDetail> getFestivalDetail(String id) async =>
      FestivalDetail.fromJson(await _get('/festivals/${Uri.encodeComponent(id)}') as Map<String, dynamic>);

  /// GET /festivals/{id}/ai-tips — 몇 초 걸릴 수 있어 상세와 따로 부릅니다.
  Future<AiTips> getAiTips(String id) async =>
      AiTips.fromJson(await _get('/festivals/${Uri.encodeComponent(id)}/ai-tips') as Map<String, dynamic>);

  /// GET /weather — 제주시 · 서귀포시 오늘부터 4일 날씨. 날씨 서비스가 멈추면 503 ApiException.
  Future<Weather> getWeather() async => Weather.fromJson(await _get('/weather') as Map<String, dynamic>);

  /// GET /local/all — 특별한 제주 전체(칩 숫자 · 오늘 서는 장 · 나만의 리스트). 모르는 칸의 곳은 건너뜁니다.
  Future<List<LocalPlace>> getLocalPlaces() async {
    final json = await _get('/local/all') as Map<String, dynamic>;
    return [
      for (final item in json['items'] as List)
        if (LocalPlace.fromJson(item as Map<String, dynamic>) case final place?) place,
    ];
  }

  /// GET /local — 한 묶음. [section] · 칸 안 거르개 [filter](logic/local_places.dart 의 sectionFilters key)는 매 묶음에 같이 보냅니다.
  /// 처음엔 [cursor] 없이, 다음엔 받은 nextCursor 를 그대로 넣습니다.
  Future<Page<LocalPlace>> getLocalPage({required LocalSection section, String? filter, int? cursor}) async {
    final query = pageQuery({'section': section.name, 'filter': filter}, cursor: cursor, size: pageSize);
    return Page.fromJson(await _get('/local$query') as Map<String, dynamic>, LocalPlace.fromJson);
  }

  /// GET /local/{id} — 특별한 제주 한 곳. 없으면 404 ApiException.
  Future<LocalPlace> getLocalPlace(String id) async {
    final place = LocalPlace.fromJson(await _get('/local/${Uri.encodeComponent(id)}') as Map<String, dynamic>);
    if (place == null) throw const ApiException('그런 곳이 없어요', statusCode: 404);
    return place;
  }

  /// POST /help/ask — 도움말 AI 자유 질문(로그인 필요). [ownKey] 는 이 요청의 헤더로만 보내고 서버는 저장하지 않습니다.
  /// 401 이면 isUnauthorized 인 ApiException, 서버에 닿지 않으면 statusCode 가 null 인 ApiException.
  Future<HelpAskResult> askHelp(String question, {required String token, String? ownKey}) async {
    final json = await _send(
      () => _client.post(
        Uri.parse('$baseUrl/help/ask'),
        headers: {..._helpHeaders(token, ownKey), 'Content-Type': 'application/json'},
        body: jsonEncode({'question': question}),
      ),
    );
    return HelpAskResult.fromJson(json as Map<String, dynamic>);
  }

  /// GET /help/usage — 오늘 남은 무료 AI 질문 수(로그인 필요).
  Future<int> getHelpUsage({required String token}) async {
    final json = await _send(() => _client.get(Uri.parse('$baseUrl/help/usage'), headers: _helpHeaders(token)));
    return ((json as Map<String, dynamic>)['free_left'] as num).toInt();
  }

  // ---- 후기 ----

  /// GET /reviews/options — 감정 · 제주어 태그 목록(화면이 목록을 따로 적지 않게)
  Future<ReviewOptions> getReviewOptions() async =>
      ReviewOptions.fromJson(await _get('/reviews/options') as Map<String, dynamic>);

  /// GET /reviews — 한 곳의 후기 한 묶음. [token] 을 주면 내 글에 mine 이 붙고 맨 앞에 옵니다(틀린 토큰이어도 401 이 아님).
  /// 처음엔 [cursor] 없이, 다음엔 받은 nextCursor 를 그대로 넣습니다.
  Future<ReviewList> getReviews(ReviewKind kind, String placeId, {String? token, int? cursor}) async {
    final query = pageQuery({'kind': kind.name, 'place_id': placeId}, cursor: cursor, size: pageSize);
    final json = await _send(
      () => _client.get(
        Uri.parse('$baseUrl/reviews$query'),
        headers: token == null ? {'Accept': 'application/json'} : _helpHeaders(token),
      ),
    );
    return ReviewList.fromJson(json as Map<String, dynamic>);
  }

  /// POST /reviews — 후기 쓰기(로그인 필요). 이미 썼으면 409, 금칙어면 400, 길이 · 감정이 틀리면 422.
  Future<Review> createReview(
    ReviewKind kind,
    String placeId, {
    required String token,
    required String body,
    String? emotion,
    List<String> tags = const [],
  }) async {
    final json = await _sendJson('POST', '/reviews', token, {
      'kind': kind.name,
      'place_id': placeId,
      'body': body,
      'emotion': emotion,
      'tags': tags,
    });
    return Review.fromJson(json as Map<String, dynamic>);
  }

  /// PATCH /reviews/{id} — 내 후기 고치기. 내 글이 아니면 404.
  Future<Review> updateReview(
    int id, {
    required String token,
    required String body,
    String? emotion,
    List<String> tags = const [],
  }) async {
    final json = await _sendJson('PATCH', '/reviews/$id', token, {'body': body, 'emotion': emotion, 'tags': tags});
    return Review.fromJson(json as Map<String, dynamic>);
  }

  /// DELETE /reviews/{id} — 내 후기 지우기(204)
  Future<void> deleteReview(int id, {required String token}) =>
      _send(() => _client.delete(Uri.parse('$baseUrl/reviews/$id'), headers: _helpHeaders(token)));

  /// POST /reviews/{id}/report — 신고. 서로 다른 3명이 신고해 숨겨졌으면 true
  Future<bool> reportReview(int id, {required String token}) async {
    final json = await _sendJson('POST', '/reviews/$id/report', token, const {});
    return (json as Map<String, dynamic>)['hidden'] == true;
  }

  /// 로그인 토큰을 붙여 JSON 본문을 보냅니다(POST · PATCH).
  Future<dynamic> _sendJson(String method, String path, String token, Map<String, dynamic> body) => _send(() {
    final request = http.Request(method, Uri.parse('$baseUrl$path'))
      ..headers.addAll({..._helpHeaders(token), 'Content-Type': 'application/json'})
      ..body = jsonEncode(body);
    return _client.send(request).then(http.Response.fromStream);
  });

  /// 로그인 토큰 헤더(도움말 AI · 후기가 함께 씀). [ownKey] 는 도움말 AI 에만
  Map<String, String> _helpHeaders(String token, [String? ownKey]) => {
    'Accept': 'application/json',
    'Authorization': 'Bearer $token',
    if (ownKey != null && ownKey.isNotEmpty) 'X-Gemini-Key': ownKey,
  };

  // ---- 공통 처리 ----

  Future<dynamic> _get(String path) =>
      _send(() => _client.get(Uri.parse('$baseUrl$path'), headers: {'Accept': 'application/json'}));

  /// 요청 하나를 보내고 JSON 으로 풉니다. GET · POST 가 같은 오류 처리를 쓰도록 요청을 함수로 받습니다.
  Future<dynamic> _send(Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request().timeout(const Duration(seconds: 60));
    } catch (_) {
      // 서버가 꺼져 있거나 주소가 틀린 경우. 앱이 죽지 않고 안내 문구를 보여 주게 합니다.
      throw const ApiException('서버에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.');
    }

    // 한글이 깨지지 않도록 바이트를 직접 UTF-8 로 풉니다.
    final text = utf8.decode(response.bodyBytes);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return text.isEmpty ? null : jsonDecode(text);
    }
    throw ApiException(_detailOf(text, response.statusCode), statusCode: response.statusCode);
  }

  /// 오류 본문 `{detail: "..."}` 에서 설명을 꺼냅니다. 모양이 다르면 기본 문구.
  String _detailOf(String text, int status) {
    try {
      final json = jsonDecode(text);
      if (json is Map && json['detail'] is String) return json['detail'] as String;
    } catch (_) {}
    if (status == 404) return '찾을 수 없어요.';
    if (status == 503) return '지금은 이 기능을 쓸 수 없어요. 잠시 후 다시 시도해 주세요.';
    return '문제가 생겼어요. (오류 $status)';
  }

  void close() => _client.close();
}
