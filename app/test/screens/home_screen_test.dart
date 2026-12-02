// 홈 화면을 가짜 서버로 그려 보는 테스트: 날씨 띠 · 지도 범례 · 분야별로 보기 · 다른 탭으로 이어 주기 · 서버 꺼짐
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/app.dart';
import 'package:jeju_hanbakwi/models/festival.dart';
import 'package:jeju_hanbakwi/screens/festival_detail_screen.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/widgets/festival_map.dart';
import 'package:jeju_hanbakwi/widgets/jeju_art_layer.dart';

import '../support.dart';

Future<void> openHome(WidgetTester tester, FakeApi api) async {
  tester.view.physicalSize = const Size(420, 4000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(JejuApp(api: api, clock: () => '2026-12-02'));
  await tester.pumpAndSettle();
}

void main() {
  final show = make('show', [12],
      kind: FestivalKind.exhibition, name: '겨울 전시', indoor: true, dates: const DateRange('2026-12-01', '2026-12-20'));
  final concert = make('concert', [12],
      kind: FestivalKind.performance, name: '송년 음악회', indoor: true, dates: const DateRange('2026-12-24', '2026-12-24'));
  final penguin = make('penguin', [1], name: '펭귄 수영대회', kind: FestivalKind.sport);
  final canola = make('canola', [4], name: '유채꽃축제');
  final all = [show, concert, penguin, canola];

  testWidgets('날씨 띠 · 지도 범례 개수 · 분야별 첫 화면은 전시', (tester) async {
    await openHome(tester, FakeApi(festivals: all));
    expect(find.text('제주에서 문화생활, 어디서 시작할까요?'), findsOneWidget);
    expect(find.text('제주시 맑음 8° ~ 12°'), findsOneWidget);
    expect(find.text('12월 기준 · 핀을 누르면 이름과 기간이 보여요'), findsOneWidget);
    expect(find.byType(FestivalMap), findsOneWidget);
    expect(find.byType(PinMark), findsNWidgets(3)); // 축제 1 · 스포츠 1 · 전시 · 공연은 같은 자리라 공연장 핀 1
    // 그림 지도: 읍면 이름 · 동지역 묶음 이름은 보이고, 동 이름은 확대 전이라 숨김. 경계 자료 출처
    expect(find.byType(JejuArtLayer), findsOneWidget);
    expect(find.text('애월읍'), findsOneWidget);
    expect(find.text('제주시 동지역'), findsOneWidget);
    expect(find.text('노형동'), findsNothing);
    expect(find.text(FestivalText.mapSource), findsOneWidget);
    expect(find.text('겨울 전시'), findsOneWidget); // 분야별로 보기: 전시
    expect(find.text('진행 중 · 12.20까지'), findsOneWidget);
    expect(find.text('전시·예술 1곳 전체 보기'), findsOneWidget);
  });

  testWidgets('분야 버튼을 바꾸면 목록이 바뀌고, 전체 보기는 문화생활 탭을 그 분야로 연다', (tester) async {
    await openHome(tester, FakeApi(festivals: all));
    await tester.tap(find.text('공연·음악').first);
    await tester.pumpAndSettle();
    expect(find.text('송년 음악회'), findsOneWidget);
    expect(find.text('D-22 · 12.24 시작'), findsOneWidget);

    await tester.tap(find.text('공연·음악 1곳 전체 보기'));
    await tester.pumpAndSettle();
    expect(find.textContaining('곧 열리는 공연·음악부터'), findsOneWidget);
    expect(find.text('유채꽃축제'), findsNothing);
  });

  testWidgets('분야별 목록을 누르면 상세로', (tester) async {
    await openHome(tester, FakeApi(festivals: all));
    await tester.tap(find.text('겨울 전시'));
    await tester.pumpAndSettle();
    expect(find.byType(FestivalDetailScreen), findsOneWidget);
    expect(find.text('공식 정보'), findsOneWidget);
  });

  testWidgets('비 오는 날: 실내 행사 보기 → 오늘 · 실내만', (tester) async {
    await openHome(tester, FakeApi(festivals: all, rainy: true));
    expect(find.text('오늘 제주에 비 소식이 있어요. 실내 전시 · 공연을 골라 봤어요.'), findsOneWidget);
    await tester.tap(find.text('오늘 열린 실내 행사 보기'));
    await tester.pumpAndSettle();
    expect(find.textContaining('오늘 12.2(수)에 열리는 문화생활'), findsOneWidget);
    expect(find.text('겨울 전시'), findsWidgets);
  });

  testWidgets('검색하면 검색어를 들고 문화생활 탭으로', (tester) async {
    await openHome(tester, FakeApi(festivals: all));
    await tester.enterText(find.byType(TextField).first, '유채');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('유채꽃축제'), findsOneWidget);
    expect(find.text('겨울 전시'), findsNothing);
  });

  testWidgets('서버가 꺼져 있어도 홈은 열리고 지도 자리에 오류 안내', (tester) async {
    await openHome(tester, FakeApi(festivals: all, failFestivals: true, failWeather: true));
    expect(find.text('제주에서 문화생활, 어디서 시작할까요?'), findsOneWidget);
    expect(find.text('이번 주말 문화생활 보기'), findsOneWidget); // 날씨가 없어도 주말 링크는 남음
    expect(find.textContaining('불러오지 못했어요'), findsWidgets);
    expect(find.byType(FestivalMap), findsNothing);
  });
}
