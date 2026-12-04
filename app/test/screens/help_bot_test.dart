// 도움말 챗봇 화면 테스트: 떠 있는 버튼 → 시트 → 목차 · 질문 · 배지 · 바로 가기
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/controllers/consent_controller.dart';
import 'package:jeju_hanbakwi/logic/consent.dart';
import 'package:jeju_hanbakwi/logic/help_ai.dart';
import 'package:jeju_hanbakwi/screens/special_screen.dart';
import 'package:jeju_hanbakwi/widgets/help_bot.dart';

import '../controllers/help_ai_controller_test.dart' show FakeLoginGate, HelpFakeApi, result;
import '../support.dart';
import 'festivals_screen_test.dart' show openHome, openTab;

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.descendant(of: find.byType(HelpSheet), matching: find.text(text)).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('네 탭 모두 오른쪽 아래에 도움말 버튼이 있다', (tester) async {
    await openHome(tester, FakeApi());
    for (final tab in [NavText.home, NavText.culture, NavText.special, NavText.myList]) {
      await openTab(tester, tab);
      expect(find.byType(HelpBotButton), findsOneWidget, reason: tab);
    }
  });

  testWidgets('버튼 → 인사말과 다섯 목차 → 질문 → 답과 배지 → 처음 목차로', (tester) async {
    await openHome(tester, FakeApi());
    await tester.tap(find.byType(HelpBotButton));
    await tester.pumpAndSettle();
    expect(find.text(HelpText.greeting), findsOneWidget);
    for (final t in HelpText.topics) {
      expect(find.descendant(of: find.byType(ActionChip), matching: find.text(t.title)), findsOneWidget);
    }

    await tapText(tester, '자주 묻는 질문');
    expect(find.textContaining('주차 · 편의시설'), findsOneWidget);
    await tapText(tester, '관광지 순환버스 정보가 있나요?');
    expect(find.text('준비 중이에요'), findsOneWidget);
    expect(find.text('아직 순환버스 자료가 없어요. 준비 중이에요.'), findsOneWidget);

    await tapText(tester, HelpText.backToTopics);
    expect(find.text(HelpText.again), findsOneWidget);
  });

  testWidgets('바로 가기를 누르면 시트가 닫히고 그 탭으로, 다시 열면 대화가 남아 있다', (tester) async {
    await openHome(tester, FakeApi());
    await tester.tap(find.byType(HelpBotButton));
    await tester.pumpAndSettle();
    await tapText(tester, '특별한 제주');
    await tapText(tester, '특별한 제주 ${HelpText.go} →');
    expect(find.byType(HelpSheet), findsNothing);
    expect(find.byType(SpecialScreen).hitTestable(), findsOneWidget);

    await tester.tap(find.byType(HelpBotButton));
    await tester.pumpAndSettle();
    expect(find.textContaining('제주만의 지역 문화와 숨은 콘텐츠'), findsOneWidget);
  });

  group('AI 자유 질문', () {
    Future<void> openSheet(WidgetTester tester) async {
      await tester.tap(find.byType(HelpBotButton));
      await tester.pumpAndSettle();
    }

    testWidgets('로그인 설정이 없으면 안내 글만', (tester) async {
      await openHome(tester, FakeApi());
      await openSheet(tester);
      expect(find.text(HelpText.aiLoginOff), findsOneWidget);
    });

    testWidgets('로그인 → 남은 횟수 → 질문 → AI 답 배지, 무료 끝나면 키 칸', (tester) async {
      final api = HelpFakeApi(usage: 1, results: [result(HelpAiOutcome.ok, answer: '후기는 준비 중이에요.', freeLeft: 0)]);
      final gate = FakeLoginGate();
      await openHome(tester, api, login: gate, consent: MemoryConsentStorage(consentRecord(DateTime(2026, 12, 4))));
      await openSheet(tester);
      // 이미 동의했으면 동의 칸 없이 바로 로그인
      await tester.tap(find.text(HelpText.aiLogin));
      await tester.pumpAndSettle();
      expect(gate.signInCalls, 1);

      // 로그인 뒤 다시 열면 남은 횟수
      await tester.tap(find.byTooltip(HelpText.close));
      await tester.pumpAndSettle();
      await openSheet(tester);
      expect(find.text(HelpText.aiFreeLeft(1)), findsOneWidget);

      await tester.enterText(find.descendant(of: find.byType(HelpSheet), matching: find.byType(TextField)), '후기는요?');
      await tester.pump(); // 보내기 버튼이 켜지도록 한 번 다시 그림
      await tester.tap(find.byTooltip(HelpText.aiSend));
      await tester.pumpAndSettle();
      expect(api.asked.map((a) => a.q), ['후기는요?']);
      expect(find.text(HelpText.aiLabel), findsOneWidget);
      expect(find.text('후기는 준비 중이에요.'), findsOneWidget);

      // 무료 0번 · 키 없음 → 키 칸
      expect(find.text(HelpText.aiKeyTitle), findsOneWidget);
    });

    testWidgets('처음 로그인은 동의 칸부터: 체크 전 잠김 · 취소 · 처리방침 화면 · 동의하면 저장 뒤 로그인', (tester) async {
      final gate = FakeLoginGate();
      final consent = MemoryConsentStorage();
      await openHome(tester, HelpFakeApi(), login: gate, consent: consent);
      await openSheet(tester);

      await tester.tap(find.text(HelpText.aiLogin));
      await tester.pumpAndSettle();
      expect(find.text(PrivacyText.consentTitle), findsOneWidget);
      FilledButton agreeButton() =>
          tester.widget<FilledButton>(find.widgetWithText(FilledButton, PrivacyText.consentAgree));
      expect(agreeButton().onPressed, isNull);

      // 취소 → 로그인 버튼으로
      await tester.tap(find.text(PrivacyText.consentCancel));
      await tester.pumpAndSettle();
      expect(find.text(PrivacyText.consentTitle), findsNothing);
      expect(gate.signInCalls, 0);

      // 처리방침 전문 → 돌아오면 동의 칸 그대로
      await tester.tap(find.text(HelpText.aiLogin));
      await tester.pumpAndSettle();
      await tester.tap(find.text('${PrivacyText.consentPolicyLink} →'));
      await tester.pumpAndSettle();
      expect(find.text(PrivacyText.draftNote), findsOneWidget);
      await tester.tap(find.byType(BackButton)); // 한국어 설정이라 pageBack() 대신 버튼을 누름
      await tester.pumpAndSettle();
      expect(find.text(PrivacyText.consentTitle), findsOneWidget);

      await tester.tap(find.text(PrivacyText.consentCheck));
      await tester.pump();
      await tester.tap(find.text(PrivacyText.consentAgree));
      await tester.pumpAndSettle();
      expect(gate.signInCalls, 1);
      expect(hasConsent(consent.record), isTrue);
    });
  });
}
