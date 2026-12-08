// 탭(홈 · 문화생활 · 나만의 리스트)을 가짜 서버로 그려 보는 화면 테스트
// 홈: 표지 → 조건 → 지도 → 3 × 3 → 카드 넘겨보기 버튼 / 문화생활: 분야 줄 · 카드 넘기기 / 나만의 리스트: 하트로 담기
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/app.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/models/festival.dart';
import 'package:jeju_hanbakwi/screens/culture_screen.dart';
import 'package:jeju_hanbakwi/screens/festivals_screen.dart';
import 'package:jeju_hanbakwi/screens/my_list_screen.dart';
import 'package:jeju_hanbakwi/widgets/cover_scene.dart';
import 'package:jeju_hanbakwi/widgets/genre_grid.dart';
import 'package:jeju_hanbakwi/widgets/genre_tabs.dart';
import 'package:jeju_hanbakwi/widgets/status_chips.dart';

import 'package:jeju_hanbakwi/logic/visited.dart';

import 'package:jeju_hanbakwi/controllers/help_ai_controller.dart';
import 'package:jeju_hanbakwi/controllers/login_controller.dart';
import 'package:jeju_hanbakwi/controllers/consent_controller.dart';
import '../support.dart';

/// 앱을 띄웁니다(첫 탭은 홈). 화면을 휴대폰보다 길게 잡아 아래쪽까지 한 번에 보이게 합니다.
/// 즐겨찾기는 휴대폰 대신 메모리에 둡니다.
Future<void> openHome(
  WidgetTester tester,
  FakeApi api, {
  MemoryFavoritesStorage? favorites,
  MemoryVisitedStorage? visited,
  MemoryPlansStorage? plans,
  LoginGate? login,
  GeminiKeyStorage? geminiKeys,
  ConsentStorage? consent,
}) async {
  tester.view.physicalSize = const Size(420, 3000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  // 표지 그림의 음표 · 팡파레는 계속 움직여서, "동작 줄이기"를 켠 기기처럼 멈춰 두고 그립니다(pumpAndSettle 이 끝나도록).
  tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await tester.pumpWidget(
    JejuApp(
      api: api,
      clock: () => '2026-12-02',
      favoritesStorage: favorites ?? MemoryFavoritesStorage(),
      visitedStorage: visited ?? MemoryVisitedStorage(),
      plansStorage: plans ?? MemoryPlansStorage(),
      // 도움말 AI: 기본은 로그인 설정 없음 · 키는 메모리(휴대폰 저장소를 건드리지 않게)
      loginGate: login ?? _NoLogin(),
      geminiKeyStorage: geminiKeys ?? MemoryGeminiKeyStorage(),
      consentStorage: consent ?? MemoryConsentStorage(),
    ),
  );
  await tester.pumpAndSettle();
}

/// 아래 탭 누르기(화면 제목과 이름이 같아 탭 막대 안에서만 찾습니다)
Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text(label)));
  await tester.pumpAndSettle();
}

/// 문화생활 탭 위 분야 줄의 칩(이름 뒤에 개수가 붙음)
Finder chip(String label) => find.descendant(of: find.byType(GenreTabs), matching: find.textContaining(label));

/// 분야 줄은 가로로 밀어야 보이는 칩이 있어, 보이게 한 뒤 누릅니다.
Future<void> tapChip(WidgetTester tester, String label) async {
  await tester.ensureVisible(chip(label));
  await tester.pumpAndSettle();
  await tester.tap(chip(label));
  await tester.pumpAndSettle();
}

void main() {
  final show = make(
    'show',
    [12],
    kind: FestivalKind.exhibition,
    name: '겨울 전시',
    indoor: true,
    dates: const DateRange('2026-12-01', '2026-12-20'),
  );
  final canola = make('canola', [4], name: '유채꽃축제', tags: ['꽃']);

  testWidgets('아래 탭 네 개, 첫 탭은 홈(로고 JEJU MOMENT)', (tester) async {
    await openHome(tester, FakeApi(festivals: const []));
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(4));
    expect(find.byType(FestivalsScreen), findsOneWidget);
    expect(find.text(Brand.name), findsOneWidget);
  });

  testWidgets('첫 배치에서 화면 폭이 0 이어도(안드로이드 시작 직후) 표지 · 카드 묶음이 죽지 않는다', (tester) async {
    tester.view.physicalSize = Size.zero;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      JejuApp(
        api: FakeApi(
          festivals: [
            make('show', [12], kind: FestivalKind.exhibition),
          ],
        ),
        clock: () => '2026-12-02',
        favoritesStorage: MemoryFavoritesStorage(),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('그림이 화면 위 · 가운데 · 아래로 나뉜다: 표지 뒤 하늘, 3 × 3 옆 사람, 맨 아래 땅', (tester) async {
    await openHome(tester, FakeApi(festivals: const []));
    for (final line in FestivalText.descriptionLines) {
      expect(find.text(line), findsOneWidget);
    }
    Rect part(CoverPart p) => tester.getRect(find.byWidgetPredicate((w) => w is CoverScene && w.part == p));
    // 하늘: 표지 안(소개 글보다 위에서 시작), 오른쪽 끝까지
    expect(part(CoverPart.sky).top, lessThan(tester.getTopLeft(find.text(FestivalText.descriptionLines.first)).dy));
    expect(part(CoverPart.sky).right, 420);
    // 사람: 3 × 3 오른쪽에 나란히(3 × 3 높이 안에 서고, 키는 3 × 3 의 절반이 넘음)
    final grid = tester.getRect(find.byType(GenreGrid));
    final person = part(CoverPart.person);
    expect(person.left, greaterThanOrEqualTo(grid.right));
    expect(person.top, greaterThanOrEqualTo(grid.top - 0.5));
    expect(person.bottom, lessThanOrEqualTo(grid.bottom + 0.5));
    expect(person.height, greaterThan(grid.height / 2));
    // 땅: 카드 넘겨보기 버튼 아래, 양옆 여백까지 꽉 = 화면 폭(420)
    final ground = part(CoverPart.ground);
    expect(ground.top, greaterThan(tester.getBottomLeft(find.text(FestivalText.deckLink(null))).dy));
    expect((ground.left, ground.width), (0, 420));
  });

  testWidgets('홈: 3 × 3 옆 「특별한 제주」 칸을 누르면 특별한 제주 탭으로', (tester) async {
    await openHome(tester, FakeApi(festivals: [show, canola]));
    expect(tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 0);
    await tester.tap(find.bySemanticsLabel(FestivalText.specialTileAria));
    await tester.pumpAndSettle();
    expect(tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex, 2);
  });

  testWidgets('홈: 표지 → 어디로 → 지도 → 3 × 3 → 카드 넘겨보기, 분야를 고르면 그 분야 카드로', (tester) async {
    await openHome(tester, FakeApi(festivals: [show, canola]));
    expect(find.text('제주에서 보내는'), findsOneWidget); // 큰 한글 제목
    double top(Finder f) => tester.getTopLeft(f).dy;
    final order = [
      find.text(Brand.name),
      find.textContaining('특별한 순간'), // 끝에 팡파레 아이콘이 붙어 있어 포함으로 찾음
      find.text('어디로'),
      find.text(FestivalText.mapHeading),
      find.text(FestivalText.kindHeading),
      find.text(FestivalText.deckLink(null)),
    ];
    for (var i = 1; i < order.length; i++) {
      expect(top(order[i]), greaterThan(top(order[i - 1])));
    }
    // 3 × 3 아래 목록 · 특산품은 이제 없음(카드는 문화생활 탭에서)
    expect(find.text('유채꽃축제'), findsNothing);

    Finder cell(String label) => find.descendant(of: find.byType(GenreGrid), matching: find.text(label));
    expect(top(cell('전시·예술')), top(cell('영화·영상'))); // 세 칸씩 한 줄
    await tester.tap(cell('축제·행사'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(FestivalText.deckLink('축제·행사')));
    await tester.pumpAndSettle();
    expect(find.byType(CultureScreen), findsOneWidget);
    expect(find.textContaining(CultureText.statusTitle(FestivalStatus.now, '축제·행사')), findsOneWidget);
    expect(find.text('유채꽃축제'), findsOneWidget);
    expect(find.text('겨울 전시'), findsNothing);
  });

  testWidgets('문화생활: 분야 줄을 바꾸면 그 분야 카드, 없는 분야는 안내', (tester) async {
    await openHome(tester, FakeApi(festivals: [show, canola]));
    await openTab(tester, NavText.culture);
    expect(find.textContaining(CultureText.statusTitle(FestivalStatus.now, '전시·예술')), findsOneWidget); // 처음엔 전시·예술
    expect(find.text('겨울 전시'), findsOneWidget);
    expect(find.text('1 / 1'), findsOneWidget); // 한 곳뿐이면 한 장에 하나

    await tapChip(tester, '축제·행사');
    expect(find.text('유채꽃축제'), findsOneWidget);
    expect(find.text('겨울 전시'), findsNothing);

    await tapChip(tester, '문화공간');
    expect(find.text(FestivalText.genreNone('문화공간')), findsOneWidget);
  });

  testWidgets('문화생활: 상태 칩 — 처음엔 진행 중, 누르면 그 상태로 다시 받고, 문화공간엔 칩이 없다', (tester) async {
    final api = FakeApi(festivals: [show, canola])
      ..statusCounts = {FestivalStatus.now: 3, FestivalStatus.soon: 36, FestivalStatus.past: 2};
    // 다른 탭(특별한 제주)의 요청도 섞여 있어 문화생활 요청만 봅니다.
    String lastCulture() => api.pageRequests.lastWhere((r) => r.startsWith('genre='));
    await openHome(tester, api);
    await openTab(tester, NavText.culture);
    expect(lastCulture(), 'genre=art&status=now');
    expect(find.text('진행 중 3'), findsOneWidget); // 칩 옆 개수
    expect(find.text('지난 2'), findsOneWidget);

    await tester.tap(find.text('곧 시작 36'));
    await tester.pumpAndSettle();
    expect(lastCulture(), 'genre=art&status=soon');
    expect(find.textContaining(CultureText.statusTitle(FestivalStatus.soon, '전시·예술')), findsOneWidget);

    await tester.tap(find.text('지난 2'));
    await tester.pumpAndSettle();
    expect(lastCulture(), 'genre=art&status=past');

    await tapChip(tester, '문화공간');
    expect(lastCulture(), 'genre=space');
    expect(find.byType(StatusChips), findsNothing);
  });

  testWidgets('문화생활: 한 장에 두 카드, 옆으로 넘기면 번호가 바뀐다', (tester) async {
    final shows = [
      for (var i = 1; i <= 3; i++)
        make('s$i', [12], kind: FestivalKind.exhibition, name: '전시 $i', dates: DateRange('2026-12-0$i', '2026-12-20')),
    ];
    await openHome(tester, FakeApi(festivals: shows));
    await openTab(tester, NavText.culture);
    expect(find.text('1–2 / 3'), findsOneWidget); // 한 장에 위아래 두 카드
    expect(find.text('전시 1'), findsOneWidget);
    expect(find.text('전시 2'), findsOneWidget);
    await tester.tap(find.byTooltip('다음 카드'));
    await tester.pumpAndSettle();
    expect(find.text('3 / 3'), findsOneWidget);
    await tester.drag(find.byType(PageView), const Offset(300, 0)); // 손가락으로 되돌리기
    await tester.pumpAndSettle();
    expect(find.text('1–2 / 3'), findsOneWidget);
  });

  testWidgets('나만의 리스트: 처음엔 비어 있고, 카드의 하트를 누르면 담기고 저장된다', (tester) async {
    final storage = MemoryFavoritesStorage();
    await openHome(tester, FakeApi(festivals: [show, canola]), favorites: storage);
    await openTab(tester, NavText.myList);
    expect(find.text(MyListText.empty), findsOneWidget);
    expect(find.text(MyListText.mapHeading), findsNothing); // 담은 곳이 없으면 지도 없이 안내만

    await tester.tap(find.text(MyListText.browse)); // 문화생활 둘러보기 → 문화생활 탭
    await tester.pumpAndSettle();
    expect(find.byType(CultureScreen), findsOneWidget);
    await tester.tap(find.byTooltip(MyListText.add));
    await tester.pumpAndSettle();
    expect(storage.saved, ['show']);

    await openTab(tester, NavText.myList);
    expect(find.byType(MyListScreen), findsOneWidget);
    expect(find.text('${MyListText.wishTab} 1곳'), findsOneWidget);
    expect(find.text('겨울 전시'), findsOneWidget);
    // 담은 곳 지도가 생기고, 카드 목록보다 위에 있음
    expect(find.text(MyListText.mapHeading), findsOneWidget);
    expect(tester.getTopLeft(find.text(MyListText.mapHeading)).dy, lessThan(tester.getTopLeft(find.text('겨울 전시')).dy));

    await tester.tap(find.byTooltip(MyListText.remove)); // 한 번 더 누르면 뺌
    await tester.pumpAndSettle();
    expect(find.text(MyListText.empty), findsOneWidget);
  });

  testWidgets('나만의 리스트: 끝나서 서버에서 빠진 것은 몇 곳인지만 알려 준다', (tester) async {
    await openHome(tester, FakeApi(festivals: [show]), favorites: MemoryFavoritesStorage(['gone', 'show']));
    await openTab(tester, NavText.myList);
    expect(find.text('${MyListText.wishTab} 1곳'), findsOneWidget);
    expect(find.text(MyListText.gone(1)), findsOneWidget);
  });

  testWidgets('나만의 리스트: 다녀왔어요를 누르면 다녀온 곳으로 옮겨지고, 되돌리면 돌아온다', (tester) async {
    final visited = MemoryVisitedStorage();
    await openHome(
      tester,
      FakeApi(festivals: [show, canola]),
      favorites: MemoryFavoritesStorage(['show', 'canola']),
      visited: visited,
    );
    await openTab(tester, NavText.myList);
    expect(find.text('${MyListText.wishTab} 2'), findsOneWidget);
    expect(find.text('${MyListText.visitedTab} 0'), findsOneWidget);

    // 날짜를 고르지 않으면 오늘(2026-12-02)로 기록
    await tester.tap(find.bySemanticsLabel('겨울 전시 ${MyListText.visit}'));
    await tester.pumpAndSettle();
    expect(visited.saved, [const Visit('show', '2026-12-02')]);
    expect(find.text('${MyListText.wishTab} 1'), findsOneWidget);
    expect(find.text('겨울 전시'), findsNothing); // 가고 싶은 곳에서는 빠짐

    await tester.tap(find.text('${MyListText.visitedTab} 1'));
    await tester.pumpAndSettle();
    expect(find.text(MyListText.visitedMapHeading), findsOneWidget);
    expect(find.text('겨울 전시'), findsOneWidget);
    expect(find.text(MyListText.visitedOn('12.2(수)')), findsOneWidget);

    await tester.tap(find.text(MyListText.undo));
    await tester.pumpAndSettle();
    expect(visited.saved, isEmpty);
    expect(find.text(MyListText.visitedEmpty), findsOneWidget);
    expect(find.text('${MyListText.wishTab} 2'), findsOneWidget);
  });

  testWidgets('나만의 리스트: 갈 날을 지우면 저장에서 빠지고, 캘린더에 행사 기간 · 갈 날 · 다녀온 날이 찍힌다', (tester) async {
    final plans = MemoryPlansStorage({'show': '2026-12-05'});
    await openHome(
      tester,
      FakeApi(festivals: [show, canola]),
      favorites: MemoryFavoritesStorage(['show', 'canola']),
      visited: MemoryVisitedStorage([const Visit('canola', '2026-12-01')]),
      plans: plans,
    );
    await openTab(tester, NavText.myList);
    // 카드 아래 갈 날 줄: 정해 둔 날이 보이고, 지우기를 누르면 저장에서 빠짐
    expect(find.text('12.5(토)'), findsOneWidget);
    await tester.tap(find.byTooltip('겨울 전시 ${MyListText.planClear}'));
    await tester.pumpAndSettle();
    expect(plans.saved, isEmpty);
    expect(find.text(MyListText.planPick), findsOneWidget);

    await tester.tap(find.text(MyListText.viewCalendar));
    await tester.pumpAndSettle();
    expect(find.text(MyListText.monthTitle('2026-12')), findsOneWidget);
    // 오늘(12.2)이 골라져 있음: 겨울 전시 기간 안
    expect(find.text('12.2(수)'), findsOneWidget);
    expect(find.text(MyListText.dayPeriod), findsWidgets);
    // 다녀온 날(12.1)을 누르면 다녀온 곳이 목록에
    await tester.tap(find.bySemanticsLabel(RegExp(r'^12\.1\(화\), 다녀온 날 1')));
    await tester.pumpAndSettle();
    expect(find.text('유채꽃축제'), findsOneWidget);
    // 다음 달로 넘기면 「이번 달」 버튼이 생기고, 1월은 날짜를 고르기 전 안내
    await tester.tap(find.byTooltip(MyListText.nextMonth));
    await tester.pumpAndSettle();
    expect(find.text(MyListText.monthTitle('2027-01')), findsOneWidget);
    expect(find.text(MyListText.pickDay), findsOneWidget);
    await tester.tap(find.text(MyListText.thisMonth));
    await tester.pumpAndSettle();
    expect(find.text(MyListText.monthTitle('2026-12')), findsOneWidget);
  });

  testWidgets('서버가 꺼져 있으면 오류 안내, 다시 시도하면 지도와 분야 개수', (tester) async {
    final api = FakeApi(festivals: [canola], failFestivals: true);
    await openHome(tester, api);
    expect(find.textContaining('불러오지 못했어요'), findsOneWidget);
    api.failFestivals = false;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.text(FestivalText.mapHeading), findsOneWidget);
    expect(find.textContaining('불러오지 못했어요'), findsNothing);
  });

  testWidgets('비 오는 날엔 실내만 보기를 권한다', (tester) async {
    await openHome(tester, FakeApi(festivals: [show, canola], rainy: true));
    expect(find.textContaining('비 소식이 있어요(강수 확률 90%)'), findsOneWidget);
  });
}

/// 로그인 설정이 없는 상태(env.json 에 Supabase 값이 없을 때와 같음)
class _NoLogin implements LoginGate {
  @override
  bool get configured => false;
  @override
  String? get token => null;
  @override
  Stream<String?> get tokenChanges => const Stream.empty();
  @override
  String? get email => null;
  @override
  Future<void> signIn() async {}
  @override
  Future<void> signOut() async {}
}
