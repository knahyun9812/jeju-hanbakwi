// 도움말 AI 상태 테스트: 로그인 · 무료 횟수 · 본인 키 · 오류 안내(웹 hooks/useHelpAi.ts 와 같은 흐름)
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/api/api_client.dart';
import 'package:jeju_hanbakwi/controllers/help_ai_controller.dart';
import 'package:jeju_hanbakwi/controllers/login_controller.dart';
import 'package:jeju_hanbakwi/logic/help_ai.dart';
import 'package:jeju_hanbakwi/logic/help_bot.dart';
import 'package:jeju_hanbakwi/models/help.dart';

import '../support.dart';

/// 가짜 로그인: signIn 을 부르면 토큰 'tok' 이 생깁니다.
class FakeLoginGate implements LoginGate {
  FakeLoginGate({this.configured = true, this.token, this.email});
  @override
  final bool configured;
  @override
  String? token;
  @override
  String? email;
  final _changes = StreamController<String?>.broadcast();
  int signInCalls = 0;

  @override
  Stream<String?> get tokenChanges => _changes.stream;

  @override
  Future<void> signIn() async {
    signInCalls++;
    _changes.add(token = 'tok');
  }

  @override
  Future<void> signOut() async => _changes.add(token = null);
}

/// /help/ask · /help/usage 만 흉내 내는 가짜 서버. [results] 를 차례로 돌려줍니다(ApiException 이면 던짐).
class HelpFakeApi extends FakeApi {
  HelpFakeApi({this.usage = 3, List<Object>? results}) : results = results ?? [];
  int usage;
  final List<Object> results;
  final asked = <({String q, String? key})>[];

  @override
  Future<int> getHelpUsage({required String token}) async => usage;

  @override
  Future<HelpAskResult> askHelp(String question, {required String token, String? ownKey}) async {
    asked.add((q: question, key: ownKey));
    final next = results.removeAt(0);
    if (next is ApiException) throw next;
    return next as HelpAskResult;
  }
}

HelpAskResult result(HelpAiOutcome outcome, {String answer = '답', int? freeLeft}) =>
    HelpAskResult(answer: answer, outcome: outcome, freeLeft: freeLeft);

void main() {
  late List<HelpAiTurn> turns;
  setUp(() => turns = []);

  HelpAiController make(HelpFakeApi api, {LoginGate? gate, String? key}) => HelpAiController(
    api: api,
    login: LoginController(gate ?? FakeLoginGate(token: 'tok')),
    keys: MemoryGeminiKeyStorage(key),
    onTurn: turns.add,
  );

  test('설정 없음 → off, 토큰 없음 → login, 로그인하면 ask', () async {
    expect(make(HelpFakeApi(), gate: FakeLoginGate(configured: false)).mode, HelpAiMode.off);
    final gate = FakeLoginGate();
    final ai = make(HelpFakeApi(), gate: gate);
    expect(ai.mode, HelpAiMode.login);
    await ai.signIn();
    await Future<void>.delayed(Duration.zero);
    expect(ai.mode, HelpAiMode.ask);
  });

  test('ok: 답이 대화 줄에 쌓이고 입력칸이 비고 남은 횟수가 바뀜. 같은 질문은 다시 안 보냄', () async {
    final api = HelpFakeApi(results: [result(HelpAiOutcome.ok, answer: '준비 중이에요.', freeLeft: 2)]);
    final ai = make(api);
    await ai.refreshUsage();
    expect(ai.freeLeft, 3);
    ai.setQuestion('  후기는요? ');
    await ai.send();
    expect(api.asked.single, (q: '후기는요?', key: null));
    expect(turns.single.answer, '준비 중이에요.');
    expect(ai.question, '');
    expect(ai.freeLeft, 2);
    ai.setQuestion('후기는요?');
    expect(ai.sendable, isFalse);
  });

  test('limit → 키 칸. 키를 저장하면 다음 질문에 X-Gemini-Key 로 실림', () async {
    final api = HelpFakeApi(
      results: [
        result(HelpAiOutcome.limit, answer: '', freeLeft: 0),
        result(HelpAiOutcome.ok, freeLeft: 0),
      ],
    );
    final ai = make(api);
    ai.setQuestion('주차?');
    await ai.send();
    expect(ai.mode, HelpAiMode.key);
    expect(ai.question, '주차?'); // ok 가 아니면 입력은 그대로
    await ai.saveKey('  AIzaX ');
    expect(ai.mode, HelpAiMode.ask);
    expect(ai.usingOwnKey, isTrue);
    await ai.send();
    expect(api.asked.last.key, 'AIzaX');
  });

  test('무료가 남아 있으면 키가 있어도 보내지 않음(무료부터)', () async {
    final api = HelpFakeApi(usage: 2, results: [result(HelpAiOutcome.ok, freeLeft: 1)]);
    final ai = make(api, key: 'AIzaX');
    await Future<void>.delayed(Duration.zero); // 저장된 키 읽기
    await ai.refreshUsage();
    ai.setQuestion('q');
    await ai.send();
    expect(api.asked.single.key, isNull);
  });

  test('401 → 다시 로그인 안내 + 로그인 칸, 서버 꺼짐 → offline 안내', () async {
    final api = HelpFakeApi(
      results: [const ApiException('서버에 연결할 수 없어요.'), const ApiException('로그인', statusCode: 401)],
    );
    final ai = make(api);
    ai.setQuestion('q');
    await ai.send();
    expect(turns.last.outcome, HelpAiOutcome.offline);
    expect(ai.mode, HelpAiMode.ask);
    await ai.send();
    expect(turns.last.outcome, HelpAiOutcome.relogin);
    expect(ai.mode, HelpAiMode.login);
  });

  test('키 지우기 → 저장소에서도 지워짐', () async {
    final storage = MemoryGeminiKeyStorage('AIzaX');
    final ai = HelpAiController(
      api: HelpFakeApi(),
      login: LoginController(FakeLoginGate(token: 'tok')),
      keys: storage,
      onTurn: turns.add,
    );
    await Future<void>.delayed(Duration.zero);
    expect(ai.hasKey, isTrue);
    await ai.clearKey();
    expect(ai.hasKey, isFalse);
    expect(storage.key, isNull);
  });
}
