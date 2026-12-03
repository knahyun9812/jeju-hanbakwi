// 특별한 제주 탭을 가짜 서버로 그려 보는 화면 테스트
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/app.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/models/local_place.dart';
import 'package:jeju_hanbakwi/screens/special_screen.dart';
import 'package:jeju_hanbakwi/widgets/local_place_card.dart';
import 'package:jeju_hanbakwi/widgets/section_chips.dart';

import '../support.dart';
import 'festivals_screen_test.dart' show openHome, openTab;

/// 칸 칩(이름 뒤에 개수가 붙음)
Finder sectionChip(String label) =>
    find.descendant(of: find.byType(SectionChips), matching: find.textContaining(label));

/// 카드 이름들(위에서부터)
List<String> cardNames(WidgetTester tester) =>
    tester.widgetList<LocalPlaceCard>(find.byType(LocalPlaceCard)).map((c) => c.place.name).toList();

// 오늘(테스트 시계)은 2026-12-02 → 2 · 7 장이 오늘 섬
final markets = [
  local('m-gs', 'market', name: '고성오일시장', marketDays: [4, 9]),
  local('m-jj', 'market', name: '제주시민속오일시장', marketDays: [2, 7]),
  local('m-pj', 'market', name: '표선오일시장', marketDays: [2, 7]),
  local('m-jm', 'market', name: '중문오일시장', marketDays: [3, 8]),
];
final oreums = [local('o-a', 'oreum', name: '군산', summary: '비고 280m')];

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

  testWidgets('오일장 칸: 오늘 열리는 장 띠 · 다음 장날 순 카드 · 칩 개수', (tester) async {
    await openHome(tester, FakeApi(locals: [...markets, ...oreums]));
    await openTab(tester, NavText.special);
    expect(find.text(SpecialText.marketToday(['제주시민속오일시장', '표선오일시장'])), findsOneWidget);
    expect(cardNames(tester), ['제주시민속오일시장', '표선오일시장', '중문오일시장', '고성오일시장']);
    expect(find.text('장날 2 · 7일 · 오늘 열려요'), findsNWidgets(2));
    expect(find.text('장날 3 · 8일 · 다음 장 12월 3일'), findsOneWidget);
    expect(sectionChip('오일장 4'), findsOneWidget);
    expect(sectionChip('오름 1'), findsOneWidget);
    expect(find.text(SpecialText.marketNote), findsOneWidget);

    // 칩을 누르면 그 칸으로
    await tester.tap(sectionChip('오름'));
    await tester.pumpAndSettle();
    expect(cardNames(tester), ['군산']);
    expect(find.text('비고 280m'), findsOneWidget);
    expect(find.text(SpecialText.oreumNote), findsOneWidget);
  });

  testWidgets('오늘 서는 장이 없으면 「다음 장날을 확인하세요」', (tester) async {
    await openHome(tester, FakeApi(locals: [markets.first]));
    await openTab(tester, NavText.special);
    expect(find.text(SpecialText.marketNone), findsOneWidget);
  });

  testWidgets('서버가 꺼져 있으면 오류 안내, 다시 시도하면 카드', (tester) async {
    final api = FakeApi(locals: markets, failLocals: true);
    await openHome(tester, api);
    await openTab(tester, NavText.special);
    expect(find.text(SpecialText.loadError), findsOneWidget);
    expect(sectionChip('오일장 '), findsNothing); // 개수는 불러온 뒤에만
    api.failLocals = false;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.byType(LocalPlaceCard), findsNWidgets(4));
  });

  testWidgets('그 칸에 곳이 없으면 빈 안내', (tester) async {
    await openHome(tester, FakeApi(locals: markets));
    await openTab(tester, NavText.special);
    final myth = sectionChip(SpecialText.sections[LocalSection.myth.name]!);
    await tester.ensureVisible(myth); // 칩 줄은 옆으로 밀어야 보임
    await tester.tap(myth);
    await tester.pumpAndSettle();
    expect(find.text(SpecialText.empty), findsOneWidget);
  });

  testWidgets('칸 거르개: 오름 걷기 부담 · 올레 짧은 길, 칸을 바꾸면 「전체」로', (tester) async {
    LocalPlace oreum(String id, String effort) => local(
      id,
      'oreum',
      oreum: {'relative_m': 1, 'altitude_m': 1, 'effort': effort, 'parking': null, 'toilet': null},
    );
    LocalPlace olle(String id, num km) => local(
      id,
      'olle',
      course: {'number': id, 'distance_km': km, 'hours': '3시간', 'start': '가', 'end': '나', 'island': false},
    );
    await openHome(
      tester,
      FakeApi(locals: [oreum('가오름', '가볍게'), oreum('땀오름', '땀 좀 나요'), olle('1', 15.1), olle('9', 7.5)]),
    );
    await openTab(tester, NavText.special);
    await tester.tap(sectionChip('오름'));
    await tester.pumpAndSettle();
    expect(cardNames(tester), ['가오름', '땀오름']);
    await tester.tap(find.widgetWithText(ChoiceChip, '땀 좀 나요'));
    await tester.pumpAndSettle();
    expect(cardNames(tester), ['땀오름']);
    expect(find.text('오름  1곳'), findsOneWidget);

    final olleChip = sectionChip('올레길');
    await tester.ensureVisible(olleChip);
    await tester.tap(olleChip);
    await tester.pumpAndSettle();
    expect(cardNames(tester), ['1', '9']); // 칸이 바뀌면 「전체」
    expect(find.text('15.1km · 3시간 · 가 → 나'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, '짧은 길(10km 이하)'));
    await tester.pumpAndSettle();
    expect(cardNames(tester), ['9']);
    expect(find.text(SpecialText.olleNote), findsOneWidget);
  });

  testWidgets('해수욕장: 여름(6~8월)에만 해수욕 철 띠', (tester) async {
    tester.view.physicalSize = const Size(420, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final beach = local(
      'b',
      'beach',
      beach: {'sand_m': 1, 'shower': true, 'parking': 1, 'visitors_last_year': 1, 'crowd': '한적해요'},
    );
    await tester.pumpWidget(
      JejuApp(
        api: FakeApi(locals: [beach]),
        clock: () => '2026-07-15',
        favoritesStorage: MemoryFavoritesStorage(),
      ),
    );
    await tester.pumpAndSettle();
    await openTab(tester, NavText.special);
    await tester.tap(sectionChip('해수욕장'));
    await tester.pumpAndSettle();
    expect(find.text(SpecialText.beachSeason), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, '한적한 곳'), findsOneWidget);
  });
}
