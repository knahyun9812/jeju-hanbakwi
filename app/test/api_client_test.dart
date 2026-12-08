// 서버 통로(api_client)와 응답 모양(models)을 가짜 http 로 시험합니다.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jeju_hanbakwi/api/api_client.dart';
import 'package:jeju_hanbakwi/config.dart';
import 'package:jeju_hanbakwi/logic/help_ai.dart';
import 'package:jeju_hanbakwi/models/festival.dart';
import 'package:jeju_hanbakwi/models/local_place.dart';
import 'package:jeju_hanbakwi/models/review.dart';

import 'support.dart';

/// 한글이 든 JSON 을 UTF-8 바이트로 돌려주는 가짜 응답
http.Response jsonResponse(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});

void main() {
  test('나눠 받기: 처음엔 cursor 없이 size=20, 다음엔 받은 next_cursor 와 같은 조건 · 마지막은 null', () async {
    final urls = <String>[];
    final api = ApiClient(
      baseUrl: 'http://api',
      client: MockClient((request) async {
        urls.add('${request.url.path}?${request.url.query}');
        final last = request.url.queryParameters.containsKey('cursor');
        return jsonResponse({
          'items': request.url.path == '/local' ? [localJson(id: 'oreum-a', section: 'oreum')] : [festivalJson()],
          'next_cursor': last ? null : 20,
          'total': 21,
          'counts': {'now': 12, 'soon': 15, 'past': 5},
        });
      }),
    );
    final first = await api.getFestivalPage(genre: FestivalGenre.art);
    final next = await api.getFestivalPage(
      genre: FestivalGenre.art,
      status: FestivalStatus.now,
      cursor: first.nextCursor,
    );
    final local = await api.getLocalPage(section: LocalSection.oreum, filter: '보통', cursor: 20);
    expect(urls, [
      '/festivals?genre=art&size=20',
      '/festivals?genre=art&status=now&cursor=20&size=20',
      '/local?section=oreum&filter=${Uri.encodeQueryComponent('보통')}&cursor=20&size=20',
    ]);
    expect(first.nextCursor, 20);
    expect(first.counts, {FestivalStatus.now: 12, FestivalStatus.soon: 15, FestivalStatus.past: 5});
    expect(first.items.single.name, '서귀포 유채꽃축제');
    expect(next.nextCursor, isNull);
    expect(local.items.single.section, LocalSection.oreum);
  });

  test('GET /festivals → 축제와 전시를 화면 모양으로 (없는 칸은 null)', () async {
    final paths = <String>[];
    final api = ApiClient(
      baseUrl: 'http://api',
      client: MockClient((request) async {
        paths.add(request.url.path);
        return jsonResponse({
          'items': [
            festivalJson(),
            festivalJson(
              id: 'jac-1',
              kind: 'exhibition',
              name: '겨울 전시',
              dates: {'start': '2026-12-01', 'end': '2026-12-20'},
              lastHeld: null,
              months: [12],
              indoor: true,
              image: {'src': 'https://x/p_t.jpg', 'alt': '포스터', 'license': '공공데이터', 'page': null},
            ),
          ],
          'total': 2,
        });
      }),
    );
    final items = await api.getFestivals();
    expect(paths, ['/festivals/all']);
    expect(items.map((f) => f.name), ['서귀포 유채꽃축제', '겨울 전시']);
    expect(items[0].kind, FestivalKind.festival);
    expect(items[0].dates, isNull);
    expect(items[0].lastHeld!.start, '2026-04-04');
    expect(items[0].image, isNull);
    expect(items[1].kind, FestivalKind.exhibition);
    expect(items[1].dates!.end, '2026-12-20');
    expect(items[1].indoor, isTrue);
    expect(items[1].image!.page, isNull);
  });

  test('모르는 분야 글자가 와도 앱이 죽지 않는다(축제로 봄)', () {
    expect(Festival.fromJson(festivalJson(kind: 'concert')).kind, FestivalKind.festival);
    // 분야 칸(genre): 서버가 주면 그대로, 모르는 글자 · 없으면 kind 로
    expect(Festival.fromJson(festivalJson(genre: 'heritage')).genre, FestivalGenre.heritage);
    expect(Festival.fromJson(festivalJson(genre: 'karaoke')).genre, FestivalGenre.festival);
    expect(Festival.fromJson(festivalJson(kind: 'sport')).genre, FestivalGenre.nature);
  });

  test('GET /festivals/{id} 상세 · 없는 id 는 404 ApiException', () async {
    final api = ApiClient(
      baseUrl: 'http://api',
      client: MockClient((request) async {
        if (request.url.path == '/festivals/nope') return jsonResponse({'detail': '그런 행사가 없어요'}, 404);
        return jsonResponse({
          ...festivalJson(),
          'info': [
            {'label': '올해 개최', 'value': '2026년 4.4 ~ 4.5'},
          ],
          'tips': ['무료로 볼 수 있어요.'],
          'venue': {
            'name': '제주문예회관',
            'address': '제주시 동광로 69',
            'notes': ['버스: 문예회관 정류장'],
            'page': 'https://x',
          },
        });
      }),
    );
    final detail = await api.getFestivalDetail('canola');
    expect(detail.festival.name, '서귀포 유채꽃축제');
    expect(detail.info.single.label, '올해 개최');
    expect(detail.tips, ['무료로 볼 수 있어요.']);
    expect(detail.venue!.notes, ['버스: 문예회관 정류장']);

    await expectLater(
      api.getFestivalDetail('nope'),
      throwsA(
        isA<ApiException>().having((e) => e.isNotFound, '404', isTrue).having((e) => e.message, '문구', '그런 행사가 없어요'),
      ),
    );
  });

  test('AI 꿀팁 · 날씨', () async {
    final api = ApiClient(
      baseUrl: 'http://api',
      client: MockClient(
        (request) async => switch (request.url.path) {
          '/festivals/canola/ai-tips' => jsonResponse({
            'tips': ['일찍 가세요'],
            'status': 'cached',
            'model': 'gemini',
          }),
          '/weather' => jsonResponse(weatherJson(rainy: true)),
          _ => jsonResponse({}, 404),
        },
      ),
    );
    final ai = await api.getAiTips('canola');
    expect(ai.tips, ['일찍 가세요']);
    expect(ai.status, 'cached');
    final weather = await api.getWeather();
    expect(weather.rainyToday, isTrue);
    expect(weather.areas.single.days.single.rainProb, 90);
  });

  test('GET /local · /local/{id}: 칸마다 다른 필드, 모르는 칸은 건너뜀, 없는 id 는 404', () async {
    final urls = <String>[];
    final api = ApiClient(
      baseUrl: 'http://api',
      client: MockClient((request) async {
        urls.add('${request.url.path}?${request.url.query}');
        if (request.url.path == '/local/nope') return jsonResponse({'detail': '그런 곳이 없어요'}, 404);
        if (request.url.path == '/local/olle-1') {
          return jsonResponse(
            localJson(
              id: 'olle-1',
              section: 'olle',
              course: {
                'number': '1',
                'distance_km': 15.1,
                'hours': '4~5시간',
                'start': '시흥초등학교',
                'end': '광치기해변',
                'island': false,
              },
            ),
          );
        }
        return jsonResponse({
          'items': [
            localJson(marketDays: [2, 7], nextMarketDay: '2026-12-07'),
            localJson(
              id: 'oreum-a',
              section: 'oreum',
              oreum: {'relative_m': 51, 'altitude_m': 301.4, 'effort': '보통', 'parking': null, 'toilet': null},
            ),
            localJson(
              id: 'beach-a',
              section: 'beach',
              beach: {'sand_m': 610, 'shower': true, 'parking': 125, 'visitors_last_year': 87087, 'crowd': '보통'},
            ),
            localJson(id: 'food-a', section: 'food', menus: ['성게국', '보말국']),
            localJson(id: 'new-a', section: 'karaoke'),
          ],
          'total': 5,
        });
      }),
    );
    final items = await api.getLocalPlaces();
    expect(urls.last, '/local/all?');
    expect(items.map((p) => p.section), [
      LocalSection.market,
      LocalSection.oreum,
      LocalSection.beach,
      LocalSection.food,
    ]);
    expect(items[0].marketDays, [2, 7]);
    expect(items[0].nextMarketDay, '2026-12-07');
    expect(items[0].info.single.value, '2 · 7일');
    expect(items[0].course, isNull);
    expect(items[1].oreum!.effort, '보통');
    expect(items[1].oreum!.parking, isNull);
    expect(items[2].beach!.parking, 125);
    expect(items[3].menus, ['성게국', '보말국']);

    final olle = await api.getLocalPlace('olle-1');
    expect(olle.course!.distanceKm, 15.1);
    expect(olle.course!.end, '광치기해변');
    await expectLater(
      api.getLocalPlace('nope'),
      throwsA(isA<ApiException>().having((e) => e.isNotFound, '404', isTrue)),
    );
  });

  test('서버가 꺼져 있으면 한국어 안내를 담은 ApiException', () async {
    final api = ApiClient(baseUrl: 'http://api', client: MockClient((_) async => throw const SocketLikeError()));
    await expectLater(
      api.getFestivals(),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, '상태', isNull)
            .having((e) => e.message, '문구', contains('연결할 수 없어요')),
      ),
    );
  });

  test('서버 주소 고르기: 비면 실행 환경 기본값, 크롬에서는 10.0.2.2 → localhost', () {
    expect(resolveApiUrl('', isWeb: true), 'http://localhost:8000');
    expect(resolveApiUrl('', isWeb: false), 'http://10.0.2.2:8000');
    expect(resolveApiUrl('http://10.0.2.2:8000/', isWeb: true), 'http://localhost:8000');
    expect(resolveApiUrl('https://api.example.com/', isWeb: false), 'https://api.example.com');
  });

  group('도움말 AI', () {
    test('POST /help/ask: 토큰 · 본인 키 헤더 · 질문 본문 → 결과', () async {
      late http.Request sent;
      final api = ApiClient(
        baseUrl: 'http://api',
        client: MockClient((request) async {
          sent = request;
          return jsonResponse({'answer': '준비 중이에요.', 'status': 'ok', 'free_left': 2});
        }),
      );
      final result = await api.askHelp('후기는요?', token: 'tok', ownKey: 'AIzaX');
      expect(sent.method, 'POST');
      expect(sent.url.path, '/help/ask');
      expect(sent.headers['Authorization'], 'Bearer tok');
      expect(sent.headers['X-Gemini-Key'], 'AIzaX');
      expect(jsonDecode(sent.body), {'question': '후기는요?'});
      expect(result.outcome, HelpAiOutcome.ok);
      expect(result.answer, '준비 중이에요.');
      expect(result.freeLeft, 2);
    });
    test('본인 키가 없으면 X-Gemini-Key 를 보내지 않고, limit 은 그대로 읽음', () async {
      late http.Request sent;
      final api = ApiClient(
        baseUrl: 'http://api',
        client: MockClient((request) async {
          sent = request;
          return jsonResponse({'answer': '', 'status': 'limit', 'free_left': 0});
        }),
      );
      final result = await api.askHelp('q', token: 'tok');
      expect(sent.headers.containsKey('X-Gemini-Key'), isFalse);
      expect(result.outcome, HelpAiOutcome.limit);
    });
    test('401 이면 isUnauthorized, 서버가 꺼져 있으면 statusCode 없음', () async {
      final api401 = ApiClient(
        baseUrl: 'http://api',
        client: MockClient((_) async => jsonResponse({'detail': '로그인'}, 401)),
      );
      await expectLater(
        api401.askHelp('q', token: 't'),
        throwsA(isA<ApiException>().having((e) => e.isUnauthorized, '401', true)),
      );
      final down = ApiClient(baseUrl: 'http://api', client: MockClient((_) async => throw Exception('꺼짐')));
      await expectLater(
        down.askHelp('q', token: 't'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', null)),
      );
    });
    test('GET /help/usage → 남은 무료 횟수', () async {
      final api = ApiClient(
        baseUrl: 'http://api',
        client: MockClient((request) async {
          expect(request.headers['Authorization'], 'Bearer tok');
          return jsonResponse({'free_limit': 3, 'free_left': 1});
        }),
      );
      expect(await api.getHelpUsage(token: 'tok'), 1);
    });
  });

  group('후기', () {
    test('GET /reviews/options → 감정 · 태그 목록과 제한', () async {
      final api = ApiClient(
        baseUrl: 'http://api',
        client: MockClient((request) async {
          expect(request.url.path, '/reviews/options');
          return jsonResponse({
            'emotions': [
              {'key': 'love', 'emoji': '😍', 'label': '좋아요'},
            ],
            'tags': [
              {'word': '지꺼지다', 'meaning': '기쁘다'},
            ],
            'max_length': 300,
            'max_tags': 5,
          });
        }),
      );
      final o = await api.getReviewOptions();
      expect(o.emotions.single.emoji, '😍');
      expect(o.tags.single.word, '지꺼지다');
      expect(o.maxTags, 5);
    });

    test('GET /reviews → 쿼리 · 토큰을 보내고 목록 · 모은 수를 받음', () async {
      final api = ApiClient(
        baseUrl: 'http://api',
        client: MockClient((request) async {
          expect(request.url.queryParameters, {'kind': 'local', 'place_id': 'jeju-5', 'size': '20'}); // 처음엔 cursor 없이
          expect(request.headers['Authorization'], 'Bearer tok');
          return jsonResponse({
            'items': [reviewJson(mine: true)],
            'total': 1,
            'emotions': {'love': 1},
            'tags': {'곱닥하다': 1},
          });
        }),
      );
      final list = await api.getReviews(ReviewKind.local, 'jeju-5', token: 'tok');
      expect(list.items.single.mine, isTrue);
      expect(list.items.single.tags, ['곱닥하다']);
      expect(list.emotions, {'love': 1});
      expect(list.tags, {'곱닥하다': 1});
    });

    test('POST · PATCH · DELETE · 신고는 토큰과 JSON 본문을 보냄', () async {
      final seen = <String>[];
      final api = ApiClient(
        baseUrl: 'http://api',
        client: MockClient((request) async {
          seen.add('${request.method} ${request.url.path}');
          expect(request.headers['Authorization'], 'Bearer tok');
          if (request.method == 'DELETE') return http.Response('', 204);
          if (request.url.path.endsWith('/report')) return jsonResponse({'hidden': true});
          final body = jsonDecode(request.body) as Map<String, dynamic>;
          expect(body['body'], '좋았어요');
          if (request.method == 'POST') expect(body['place_id'], 'canola');
          return jsonResponse(reviewJson(), request.method == 'POST' ? 201 : 200);
        }),
      );
      await api.createReview(ReviewKind.festival, 'canola', token: 'tok', body: '좋았어요', emotion: 'love');
      await api.updateReview(7, token: 'tok', body: '좋았어요', tags: ['지꺼지다']);
      await api.deleteReview(7, token: 'tok');
      expect(await api.reportReview(7, token: 'tok'), isTrue);
      expect(seen, ['POST /reviews', 'PATCH /reviews/7', 'DELETE /reviews/7', 'POST /reviews/7/report']);
    });

    test('이미 썼으면 409 를 상태 코드와 함께', () async {
      final api = ApiClient(
        baseUrl: 'http://api',
        client: MockClient((_) async => jsonResponse({'detail': '이미 후기를 남겼어요'}, 409)),
      );
      expect(
        () => api.createReview(ReviewKind.festival, 'canola', token: 'tok', body: 'x'),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 409)),
      );
    });
  });
}

/// 네트워크가 끊긴 것을 흉내 내는 오류
class SocketLikeError implements Exception {
  const SocketLikeError();
}
