// 문화생활 카드 → 상세 화면: 분야 띠 · 하트 · 공식 정보 · 데이터 꿀팁 · AI 꿀팁(참고용) · 장소 안내 · 카드로 돌아가기
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/models/festival.dart';
import 'package:jeju_hanbakwi/screens/culture_screen.dart';
import 'package:jeju_hanbakwi/screens/festival_detail_screen.dart';

import '../support.dart';
import 'festivals_screen_test.dart' show openHome, openTab, tapChip;

void main() {
  final show = make(
    'show',
    [12],
    kind: FestivalKind.exhibition,
    name: '겨울 전시',
    place: '제주문예회관 제1전시실',
    dates: const DateRange('2026-12-01', '2026-12-20'),
  );
  final canola = make('canola', [4], name: '유채꽃축제');

  testWidgets('카드를 누르면 상세: 공식 정보 · 꿀팁 · AI 참고용 · 장소 안내', (tester) async {
    await openHome(tester, FakeApi(festivals: [show, canola]));
    await openTab(tester, NavText.culture);
    await tester.tap(find.text('겨울 전시'));
    await tester.pumpAndSettle();

    expect(find.byType(FestivalDetailScreen), findsOneWidget);
    expect(find.text('전시·예술 · 12.1 ~ 12.20'), findsOneWidget);
    expect(find.text('공식 정보'), findsOneWidget);
    expect(find.text('2026년 12.1 ~ 12.20'), findsOneWidget);
    expect(find.text('무료로 볼 수 있어요.'), findsOneWidget);
    expect(find.text('AI 참고용'), findsOneWidget);
    expect(find.text('일찍 가면 한적해요.'), findsOneWidget);
    expect(find.text('제주문예회관 · 제주시 동광로 69'), findsOneWidget);
  });

  testWidgets('하트를 누르면 「담았어요」, 「← 축제·행사 카드」는 문화생활 탭을 그 분야로', (tester) async {
    await openHome(tester, FakeApi(festivals: [show, canola]));
    await openTab(tester, NavText.culture);
    await tapChip(tester, '축제·행사');
    await tester.tap(find.text('유채꽃축제'));
    await tester.pumpAndSettle();

    await tester.tap(find.text(MyListText.add));
    await tester.pumpAndSettle();
    expect(find.text(MyListText.saved), findsOneWidget);

    await tester.tap(find.text('← 축제·행사 ${DetailText.backToDeck}'));
    await tester.pumpAndSettle();
    expect(find.byType(FestivalDetailScreen), findsNothing);
    expect(find.byType(CultureScreen), findsOneWidget);
    expect(find.textContaining(CultureText.statusTitle(FestivalStatus.now, '축제·행사')), findsOneWidget);
  });

  testWidgets('AI 꿀팁이 없으면 준비하지 못했다는 안내', (tester) async {
    final api = FakeApi(festivals: [show])..aiTips = const AiTips(tips: [], status: 'unavailable');
    await openHome(tester, api);
    await openTab(tester, NavText.culture);
    await tester.tap(find.text('겨울 전시'));
    await tester.pumpAndSettle();
    expect(find.textContaining('AI 꿀팁을 아직 준비하지 못했어요'), findsOneWidget);
  });
}
