// 첫 화면(문화생활)을 가짜 서버로 그려 보는 화면 테스트: 불러오는 중 · 오류 · 결과 없음 · 카드 · 상세에서 온 요청
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/app.dart';
import 'package:jeju_hanbakwi/app_scope.dart';
import 'package:jeju_hanbakwi/models/festival.dart';
import 'package:jeju_hanbakwi/screens/festivals_screen.dart';
import 'package:jeju_hanbakwi/widgets/genre_grid.dart';

import '../support.dart';

/// 앱을 띄웁니다(첫 화면이 곧 문화생활). 화면을 휴대폰보다 길게 잡아 카드가 여러 장 보이게 합니다.
Future<void> openHome(WidgetTester tester, FakeApi api) async {
  tester.view.physicalSize = const Size(420, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(JejuApp(api: api, clock: () => '2026-12-02'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('탭 없이 첫 화면이 곧 문화생활(아래 탭 · 옆 메뉴 없음)', (tester) async {
    await openHome(tester, FakeApi(festivals: const []));
    expect(find.byType(FestivalsScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text(Brand.name), findsOneWidget); // 로고 JEJU MOMENT
  });

  final show = make('show', [12],
      kind: FestivalKind.exhibition, name: '겨울 전시', indoor: true, dates: const DateRange('2026-12-01', '2026-12-20'));
  final canola = make('canola', [4], name: '유채꽃축제', tags: ['꽃'], highlights: ['유채 RUN']);

  testWidgets('카드 · 개수 · 분야 표시, 분류를 고르면 걸러진다', (tester) async {
    await openHome(tester, FakeApi(festivals: [show, canola]));
    expect(find.text('겨울 전시'), findsOneWidget);
    expect(find.text('유채꽃축제'), findsOneWidget);
    expect(find.textContaining('2곳'), findsOneWidget);
    expect(find.text('지금 열려 있어요'), findsOneWidget); // 전시 카드 표시
    expect(find.text('즐길 거리 유채 RUN'), findsOneWidget);

    await tester.ensureVisible(find.text('꽃 축제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('꽃 축제'));
    await tester.pumpAndSettle();
    expect(find.text('겨울 전시'), findsNothing);
    expect(find.textContaining('곧 열리는 꽃 축제부터'), findsOneWidget);
  });

  testWidgets('표지 → 어디로 · 무엇을 · 언제 → 지도 → 분야 아홉 칸(3 × 3): 누르면 그 분야, 행사가 없는 칸은 안내', (tester) async {
    await openHome(tester, FakeApi(festivals: [show, canola]));
    expect(find.text('JEJU MOMENT'), findsOneWidget); // 로고
    expect(find.text('제주에서 보내는'), findsOneWidget); // 큰 한글 제목
    expect(find.text('특별한 순간'), findsOneWidget);
    // 위에서 아래로: 표지 → 조건(어디로) → 지도 → 분야별로 보기(아홉 칸) → 목록
    double top(Finder f) => tester.getTopLeft(f).dy;
    final order = [
      find.text('JEJU MOMENT'),
      find.text('특별한 순간'),
      find.text('어디로'),
      find.text(FestivalText.mapHeading),
      find.text(FestivalText.kindHeading),
      find.textContaining('곧 열리는 문화생활부터'),
    ];
    for (var i = 1; i < order.length; i++) {
      expect(top(order[i]), greaterThan(top(order[i - 1])));
    }
    // 아홉 칸은 세 칸씩 세 줄. 지도 범례에도 분야 이름이 있어 3 × 3 칸 안에서만 찾습니다.
    Finder cell(String label) => find.descendant(of: find.byType(GenreGrid), matching: find.text(label));
    expect(top(cell('전시·예술')), top(cell('영화·영상')));
    expect(top(cell('축제·행사')), greaterThan(top(cell('전시·예술'))));

    await tester.ensureVisible(cell('전시·예술'));
    await tester.pumpAndSettle();
    await tester.tap(cell('전시·예술'));
    await tester.pumpAndSettle();
    expect(find.textContaining('곧 열리는 전시·예술부터'), findsOneWidget);
    expect(find.text('유채꽃축제'), findsNothing);

    await tester.tap(cell('전시·예술')); // 한 번 더 누르면 전체
    await tester.pumpAndSettle();
    expect(find.text('유채꽃축제'), findsOneWidget);

    await tester.ensureVisible(cell('문화공간'));
    await tester.pumpAndSettle();
    await tester.tap(cell('문화공간'));
    await tester.pumpAndSettle();
    expect(find.text(FestivalText.genreNone('문화공간')), findsOneWidget);
  });

  testWidgets('맞는 것이 없으면 안내와 조건 지우기', (tester) async {
    await openHome(tester, FakeApi(festivals: [canola]));
    // 칩 줄은 가로로 밀어야 보이므로 먼저 보이게 합니다.
    await tester.ensureVisible(find.text('실내만 보기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('실내만 보기'));
    await tester.pumpAndSettle();
    expect(find.text('조건에 맞는 행사가 없어요. 조건을 줄여 보세요.'), findsOneWidget);
    await tester.tap(find.text('조건 지우기'));
    await tester.pumpAndSettle();
    expect(find.text('유채꽃축제'), findsOneWidget);
  });

  testWidgets('서버가 꺼져 있으면 오류 안내, 다시 시도하면 목록', (tester) async {
    final api = FakeApi(festivals: [canola], failFestivals: true);
    await openHome(tester, api);
    expect(find.textContaining('불러오지 못했어요'), findsOneWidget);
    api.failFestivals = false;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.text('유채꽃축제'), findsOneWidget);
  });

  testWidgets('다른 화면이 보낸 요청(전시 · 이번 주말)으로 다시 거른다', (tester) async {
    await openHome(tester, FakeApi(festivals: [show, canola]));
    final shell = AppScope.of(tester.element(find.byType(FestivalsScreen))).shell;
    shell.goFestivals(genre: FestivalGenre.art, when: 'weekend');
    await tester.pumpAndSettle();
    expect(find.textContaining('이번 주말 12.5(토) ~ 12.6(일)에 열리는 전시·예술'), findsOneWidget);
    expect(find.text('유채꽃축제'), findsNothing);
    expect(find.text('겨울 전시'), findsOneWidget);
  });

  testWidgets('비 오는 날엔 실내만 보기를 권한다', (tester) async {
    await openHome(tester, FakeApi(festivals: [show, canola], rainy: true));
    expect(find.textContaining('비 소식이 있어요(강수 확률 90%)'), findsOneWidget);
  });
}
