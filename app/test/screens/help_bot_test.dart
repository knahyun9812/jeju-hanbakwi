// 도움말 챗봇 화면 테스트: 떠 있는 버튼 → 시트 → 목차 · 질문 · 배지 · 바로 가기
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/screens/special_screen.dart';
import 'package:jeju_hanbakwi/widgets/help_bot.dart';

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
}
