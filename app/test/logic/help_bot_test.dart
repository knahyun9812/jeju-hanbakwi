// 도움말 챗봇 대화 줄 테스트(웹 lib/helpBot.test.ts 와 같은 경우)
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/logic/help_bot.dart';

void main() {
  group('helpThread', () {
    test('아무것도 안 골랐으면 인사말 하나', () {
      final thread = helpThread([]);
      expect(thread, hasLength(1));
      expect(thread.single.text, HelpText.greeting);
      expect(thread.single.fromMe, isFalse);
    });
    test('목차를 고르면 내 말풍선(제목) + 탭 설명과 바로 가기', () {
      final thread = helpThread([const HelpPick('culture')]);
      expect(thread[1].fromMe, isTrue);
      expect(thread[1].text, '문화생활');
      expect(thread[2].text, contains('문화생활 검색 및 참여 정보 안내'));
      expect(thread[2].link?.tab, 1);
    });
    test('질문을 고르면 정해 둔 답과 상태(준비 중 등)', () {
      final thread = helpThread([const HelpPick('my'), const HelpPick('my', 1)]);
      expect(thread[thread.length - 2].text, '후기는 어떻게 써요?');
      expect(thread.last.status, HelpStatus.soon);
    });
    test('처음 목차로', () {
      final thread = helpThread([const HelpPick('home'), const HelpPick(null)]);
      expect(thread[thread.length - 2].text, HelpText.backToTopics);
      expect(thread.last.text, HelpText.again);
    });
    test('없는 목차 · 질문 번호는 건너뜀', () {
      expect(helpThread([const HelpPick('faq', 99), const HelpPick('없음')]), hasLength(1));
    });
  });

  group('helpChoices', () {
    test('처음에는 다섯 목차', () {
      expect(helpChoices([]).map((c) => c.label), ['홈', '문화생활', '특별한 제주', '나만의 리스트', '자주 묻는 질문']);
    });
    test('목차 안에서는 그 질문들 + 처음 목차로', () {
      final choices = helpChoices([const HelpPick('faq')]);
      expect(choices, hasLength(5));
      expect(choices[3].label, contains('순환버스'));
      expect(choices[4].pick.topic, isNull);
    });
    test('처음 목차로를 누르면 다시 다섯 목차', () {
      expect(currentTopic([const HelpPick('home'), const HelpPick(null)]), isNull);
      expect(helpChoices([const HelpPick('home'), const HelpPick(null)]), hasLength(5));
    });
  });

  test('모든 목차에 질문이 있고, 바로 가기는 탭 네 곳(자주 묻는 질문은 없음)', () {
    for (final t in HelpText.topics) {
      expect(t.questions, isNotEmpty);
    }
    expect(HelpText.topics.map((t) => t.link?.tab), [0, 1, 2, 3, null]);
    final soon = [
      for (final t in HelpText.topics)
        for (final q in t.questions)
          if (q.status == HelpStatus.soon) q.q,
    ];
    expect(soon, containsAll(['후기는 어떻게 써요?', '관광지 순환버스 정보가 있나요?', '인기 · 신규 추천이 있나요?']));
  });
}
