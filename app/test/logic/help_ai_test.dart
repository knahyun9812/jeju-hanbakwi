// 도움말 AI 자유 질문 계산 테스트(웹 lib/helpAi.test.ts 와 같은 경우)
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/logic/help_ai.dart';

void main() {
  test('questionProblem: 빈칸 · 200자 넘음', () {
    expect(questionProblem('   '), QuestionProblem.empty);
    expect(questionProblem('a' * 201), QuestionProblem.long);
    expect(questionProblem('  ${'a' * 200}  '), isNull);
  });

  test('canSend: 보내는 중 잠금 · 방금 답 받은 같은 질문은 다시 안 보냄', () {
    expect(canSend('주차?', sending: false), isTrue);
    expect(canSend('주차?', sending: true), isFalse);
    expect(canSend(' 주차? ', sending: false, lastAnswered: '주차?'), isFalse);
    expect(canSend('', sending: false), isFalse);
  });

  test('shouldSendOwnKey: 키가 있고 무료가 0 이거나 모를 때만', () {
    expect(shouldSendOwnKey(null, 0), isFalse);
    expect(shouldSendOwnKey('k', 2), isFalse);
    expect(shouldSendOwnKey('k', 0), isTrue);
    expect(shouldSendOwnKey('k', null), isTrue);
  });

  test('cleanKey · needsKey · outcomeOf', () {
    expect(cleanKey('  AIza1 '), 'AIza1');
    expect(cleanKey('   '), isNull);
    expect(needsKey(HelpAiOutcome.limit), isTrue);
    expect(needsKey(HelpAiOutcome.badKey), isTrue);
    expect(needsKey(HelpAiOutcome.ok), isFalse);
    expect(outcomeOf('bad_key'), HelpAiOutcome.badKey);
    expect(outcomeOf('새값'), HelpAiOutcome.unavailable);
  });

  group('helpAiMode', () {
    HelpAiMode mode({
      bool configured = true,
      bool checking = false,
      String? token = 't',
      bool askKey = false,
      int? freeLeft,
      bool hasKey = false,
    }) => helpAiMode(
      configured: configured,
      checking: checking,
      token: token,
      askKey: askKey,
      freeLeft: freeLeft,
      hasKey: hasKey,
    );
    test('설정 없음 → 확인 중 → 로그인 필요', () {
      expect(mode(configured: false), HelpAiMode.off);
      expect(mode(checking: true), HelpAiMode.checking);
      expect(mode(token: null), HelpAiMode.login);
    });
    test('limit · bad_key 뒤, 또는 무료 0번인데 키 없음 → 키 칸', () {
      expect(mode(askKey: true), HelpAiMode.key);
      expect(mode(freeLeft: 0), HelpAiMode.key);
      expect(mode(freeLeft: 0, hasKey: true), HelpAiMode.ask);
      expect(mode(freeLeft: 2), HelpAiMode.ask);
    });
  });
}
