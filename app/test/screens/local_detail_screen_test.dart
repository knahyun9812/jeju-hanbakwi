// 특별한 제주 상세 · 하트 · 나만의 리스트를 가짜 서버로 그려 보는 화면 테스트
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/models/local_place.dart';
import 'package:jeju_hanbakwi/screens/local_detail_screen.dart';
import 'package:jeju_hanbakwi/screens/special_screen.dart';
import 'package:jeju_hanbakwi/widgets/local_place_card.dart';

import '../support.dart';
import 'festivals_screen_test.dart' show openHome, openTab;
import 'special_screen_test.dart' show sectionChip;

// 오늘(테스트 시계)은 2026-12-02 → 2 · 7 장이 오늘 섬
final jejuMarket = local('m-jj', 'market', name: '제주시민속오일시장', marketDays: [2, 7], summary: '제주에서 가장 큰 오일장');
final gunsan = local('o-gs', 'oreum', name: '군산', summary: '비고 280m');

void main() {
  testWidgets('카드 → 상세: 칸 띠 · 장날 한 줄 · 소개 · 정보 표, 「← 오름」 은 그 칸으로 돌아감', (tester) async {
    await openHome(tester, FakeApi(locals: [jejuMarket, gunsan]));
    await openTab(tester, NavText.special);
    await tester.tap(find.text('제주시민속오일시장'));
    await tester.pumpAndSettle();
    expect(find.byType(LocalDetailScreen), findsOneWidget);
    expect(find.text('오일장 · 제주시'), findsOneWidget);
    expect(find.text('장날 2 · 7일 · 오늘 열려요'), findsOneWidget);
    expect(find.text('제주에서 가장 큰 오일장'), findsOneWidget); // 한 줄에 소개가 없으니 따로
    expect(find.text(SpecialText.infoHeading), findsOneWidget);
    expect(find.text(SpecialText.mapLink), findsOneWidget);
    await tester.tap(find.text(SpecialText.back('오일장')));
    await tester.pumpAndSettle();
    expect(find.byType(LocalDetailScreen), findsNothing);

    // 오름 칸에서 연 상세의 「← 오름」 → 특별한 제주 탭 오름 칸
    await tester.tap(sectionChip('오름'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('군산'));
    await tester.pumpAndSettle();
    expect(find.text('비고 280m'), findsOneWidget);
    await tester.tap(find.text(SpecialText.back('오름')));
    await tester.pumpAndSettle();
    expect(find.byType(SpecialScreen), findsOneWidget);
    expect(find.widgetWithText(LocalPlaceCard, '군산'), findsOneWidget);
  });

  testWidgets('상세: 없는 곳은 「찾는 곳이 없어요」, 서버가 꺼지면 다시 시도', (tester) async {
    final api = FakeApi(locals: [jejuMarket]);
    await openHome(tester, api);
    final context = tester.element(find.byType(Scaffold).first);
    LocalDetailScreen.open(context, 'nope');
    await tester.pumpAndSettle();
    expect(find.text(SpecialText.notFound), findsOneWidget);
    await tester.tap(find.text(SpecialText.back(SpecialText.title)));
    await tester.pumpAndSettle();
    expect(find.byType(SpecialScreen), findsOneWidget);

    api.failLocals = true;
    LocalDetailScreen.open(tester.element(find.byType(SpecialScreen)), 'm-jj');
    await tester.pumpAndSettle();
    expect(find.text(SpecialText.loadError), findsOneWidget);
    api.failLocals = false;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.text('오일장 · 제주시'), findsOneWidget);
  });

  testWidgets('하트: 카드에서 담으면 같은 저장소에 들어가고, 나만의 리스트에 지도 · 특별한 제주 카드가 생긴다', (tester) async {
    final storage = MemoryFavoritesStorage();
    await openHome(tester, FakeApi(locals: [jejuMarket, gunsan]), favorites: storage);
    await openTab(tester, NavText.special);
    await tester.tap(
      find.descendant(of: find.widgetWithText(LocalPlaceCard, '제주시민속오일시장'), matching: find.byTooltip(MyListText.add)),
    );
    await tester.pumpAndSettle();
    expect(storage.saved, ['m-jj']);

    await openTab(tester, NavText.myList);
    expect(find.text('${MyListText.wishTab} 1곳'), findsOneWidget);
    expect(find.text(MyListText.mapHeading), findsOneWidget);
    expect(find.text('${SpecialText.localHeading} 1곳'), findsOneWidget);
    expect(find.widgetWithText(LocalPlaceCard, '제주시민속오일시장'), findsOneWidget);
    expect(find.text(MyListText.gone(1)), findsNothing);

    // 상세의 하트로 빼면 비어 있음 안내
    await tester.tap(find.text('제주시민속오일시장'));
    await tester.pumpAndSettle();
    expect(find.text(MyListText.saved), findsOneWidget);
    await tester.tap(find.text(MyListText.saved));
    await tester.pumpAndSettle();
    expect(storage.saved, isEmpty);
    // 앱이 한국어라 뒤로 버튼 이름이 'Back' 이 아니어서 pageBack() 대신 버튼을 직접 누릅니다.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text(MyListText.empty), findsOneWidget);
  });

  testWidgets('특별한 제주를 못 불러와도 나만의 리스트는 그쪽 담은 곳을 「빠짐」으로 세지 않는다', (tester) async {
    await openHome(
      tester,
      FakeApi(locals: [jejuMarket], failLocals: true),
      favorites: MemoryFavoritesStorage(['m-jj']),
    );
    await openTab(tester, NavText.myList);
    expect(find.textContaining('빠진'), findsNothing);
  });

  test('칸 이름은 칸 순서와 같은 여섯 개', () {
    expect(
      [for (final s in LocalSection.values) SpecialText.sections[s.name]],
      ['오일장', '오름', '해수욕장', '올레길', '향토음식', '신화와 박물관'],
    );
  });
}
