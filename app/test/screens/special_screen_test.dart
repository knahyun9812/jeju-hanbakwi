// 특별한 제주 탭을 가짜 서버로 그려 보는 화면 테스트
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/screens/special_screen.dart';

import '../support.dart';
import 'festivals_screen_test.dart' show openHome, openTab;

void main() {
  testWidgets('아래 탭 막대 4칸: 특별한 제주는 3번째, 나만의 리스트는 맨 오른쪽', (tester) async {
    await openHome(tester, FakeApi());
    final labels = tester
        .widgetList<NavigationDestination>(find.byType(NavigationDestination))
        .map((d) => d.label)
        .toList();
    expect(labels, [NavText.home, NavText.culture, NavText.special, NavText.myList]);
    await openTab(tester, NavText.special);
    expect(find.byType(SpecialScreen), findsOneWidget);
    expect(find.text(SpecialText.hint), findsOneWidget);
  });
}
