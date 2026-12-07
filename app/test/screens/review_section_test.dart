// 상세 아래 「방문 후기」 칸: 로그인 안 함 · 다녀온 곳 아님 · 쓰기 → 내 후기 수정 · 삭제 · 신고 · 서버 꺼짐,
// 나만의 리스트 「다녀온 곳」 카드의 「후기 쓰기」 → 상세의 후기 칸
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/api/api_client.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/controllers/consent_controller.dart';
import 'package:jeju_hanbakwi/logic/consent.dart';
import 'package:jeju_hanbakwi/logic/visited.dart';
import 'package:jeju_hanbakwi/models/festival.dart';
import 'package:jeju_hanbakwi/screens/festival_detail_screen.dart';
import 'package:jeju_hanbakwi/screens/local_detail_screen.dart';
import 'package:jeju_hanbakwi/widgets/review_section.dart';

import '../controllers/help_ai_controller_test.dart' show FakeLoginGate;
import '../support.dart';
import 'festivals_screen_test.dart' show openHome, openTab;

final show = make(
  'show',
  [12],
  kind: FestivalKind.exhibition,
  name: '겨울 전시',
  dates: const DateRange('2026-12-01', '2026-12-20'),
);

/// 나만의 리스트 → 다녀온 곳 → 「후기 쓰기」로 상세 후기 칸을 엽니다.
Future<void> openFromMyList(WidgetTester tester) async {
  await openTab(tester, NavText.myList);
  await tester.tap(find.text('${MyListText.visitedTab} 1'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(ReviewText.writeButton));
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.pumpAndSettle();
  await tester.tap(find.text(text).last);
  await tester.pumpAndSettle();
}

void main() {
  final visitedShow = MemoryVisitedStorage([const Visit('show', '2026-12-01')]);

  const down503 = ApiException('후기를 잠시 불러오지 못했어요. 잠시 뒤 다시 시도해 주세요.', statusCode: 503);

  testWidgets('로그인 안 함: 쓰기 칸은 보이고, 남기기를 누르면 로그인 안내 → 로그인 뒤 쓴 글 그대로 남기기', (tester) async {
    final api = FakeApi(festivals: [show])..reviews = [otherReview()];
    await openHome(
      tester,
      api,
      visited: visitedShow,
      login: FakeLoginGate(),
      consent: MemoryConsentStorage(consentRecord(DateTime(2026, 12, 7))),
    );
    await openFromMyList(tester);

    expect(find.byType(FestivalDetailScreen), findsOneWidget);
    expect(find.text('${ReviewText.heading} 1개'), findsOneWidget);
    expect(find.text('바람이 좋아요'), findsOneWidget);
    expect(find.text('😌 1'), findsOneWidget);
    expect(find.text('#곱닥하다 1'), findsOneWidget);
    expect(find.text(ReviewText.writeHeading), findsOneWidget);

    await tester.enterText(find.byType(TextField), '전시가 곱닥했어요');
    await tester.pump();
    await tapText(tester, ReviewText.submit);
    expect(find.text(ReviewText.needLogin), findsOneWidget);
    expect(api.reviews.length, 1); // 아직 안 보냄

    await tester.tap(find.text(ReviewText.loginButton));
    await tester.pumpAndSettle();
    expect(find.text('전시가 곱닥했어요'), findsOneWidget); // 쓴 글은 그대로
    await tapText(tester, ReviewText.submit);
    expect(find.text(ReviewText.saved), findsOneWidget);
    expect(find.text(ReviewText.mineLabel), findsOneWidget);
    expect(api.reviews.first.body, '전시가 곱닥했어요');
  });

  testWidgets('로그인 안 함 + 동의 전: 로그인 안내 → 동의 칸, 신고는 로그인 안내만', (tester) async {
    final api = FakeApi(festivals: [show])..reviews = [otherReview()];
    await openHome(tester, api, visited: visitedShow, login: FakeLoginGate());
    await openFromMyList(tester);
    await tester.enterText(find.byType(TextField), '좋아요');
    await tester.pump();
    await tapText(tester, ReviewText.submit);
    await tester.tap(find.text(ReviewText.loginButton));
    await tester.pumpAndSettle();
    expect(find.text(PrivacyText.consentTitle), findsOneWidget);

    await tapText(tester, ReviewText.report);
    expect(find.text(ReviewText.reportLogin), findsOneWidget);
    expect(api.reported, isEmpty);
  });

  testWidgets('로그인 + 다녀온 곳: 쓰기 → 내 후기 → 수정 → 삭제', (tester) async {
    final api = FakeApi(festivals: [show]);
    await openHome(
      tester,
      api,
      visited: visitedShow,
      login: FakeLoginGate(token: 'tok'),
      consent: MemoryConsentStorage(consentRecord(DateTime(2026, 12, 4))),
    );
    await openFromMyList(tester);
    expect(find.text(ReviewText.empty), findsOneWidget);
    expect(find.text(ReviewText.writeHeading), findsOneWidget);

    await tester.enterText(find.byType(TextField), '그림이 곱닥했어요');
    await tester.pump();
    await tapText(tester, '😍 좋아요');
    await tapText(tester, '곱닥하다');
    await tapText(tester, ReviewText.submit);
    expect(find.text(ReviewText.saved), findsOneWidget);
    expect(find.text(ReviewText.mineLabel), findsOneWidget);
    expect(find.text('그림이 곱닥했어요'), findsOneWidget);
    expect(find.text('😍 1'), findsOneWidget);
    expect(find.text(ReviewText.writeHeading), findsNothing); // 한 곳에 하나만

    await tapText(tester, ReviewText.edit);
    expect(find.text(ReviewText.editHeading), findsOneWidget);
    await tester.enterText(find.byType(TextField), '다시 가고 싶어요');
    await tester.pump();
    await tapText(tester, ReviewText.save);
    expect(find.text('다시 가고 싶어요'), findsOneWidget);
    expect(find.textContaining(ReviewText.edited), findsOneWidget);

    await tapText(tester, ReviewText.delete);
    expect(find.text(ReviewText.deleteConfirm), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, ReviewText.delete));
    await tester.pumpAndSettle();
    expect(find.text(ReviewText.deleted), findsOneWidget);
    expect(api.reviews, isEmpty);
    expect(find.text(ReviewText.writeHeading), findsOneWidget);
  });

  testWidgets('로그인했지만 다녀온 곳이 아니면 남기기를 누를 때 안내, 남의 후기는 신고', (tester) async {
    final api = FakeApi(festivals: [show])..reviews = [otherReview()];
    await openHome(tester, api, login: FakeLoginGate(token: 'tok'));
    await openTab(tester, NavText.culture);
    await tester.tap(find.text('겨울 전시'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(ReviewSection));
    await tester.enterText(find.byType(TextField), '좋아요');
    await tester.pump();
    await tapText(tester, ReviewText.submit);
    expect(find.text(ReviewText.notVisited), findsOneWidget);
    expect(api.reviews.length, 1);

    await tapText(tester, ReviewText.report);
    await tester.tap(find.widgetWithText(FilledButton, ReviewText.report));
    await tester.pumpAndSettle();
    expect(api.reported, [1]);
    expect(find.text(ReviewText.reported), findsOneWidget);
  });

  testWidgets('서버가 꺼져 있으면 오류 + 다시 불러오기, 쓰기 칸은 그대로', (tester) async {
    final api = FakeApi(festivals: [show])..failReviews = true;
    await openHome(tester, api, visited: visitedShow);
    await openFromMyList(tester);
    expect(find.text('겨울 전시'), findsWidgets);
    expect(find.text('서버에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);

    api
      ..failReviews = false
      ..reviews = [otherReview()];
    await tapText(tester, ReviewText.retry);
    expect(find.text('바람이 좋아요'), findsOneWidget);
  });

  testWidgets('DB 가 꺼져 503 이면 서버 문구 + 다시 불러오기, 감정 · 태그가 있는 쓰기 칸은 그대로', (tester) async {
    final api = FakeApi(festivals: [show])..reviewListError = down503;
    await openHome(tester, api, visited: visitedShow);
    await openFromMyList(tester);
    expect(find.text(down503.message), findsOneWidget);
    expect(find.text(ReviewText.empty), findsNothing); // 오류를 빈 목록으로 숨기지 않음
    expect(find.text('😍 좋아요'), findsOneWidget);
    expect(find.text(ReviewText.retry), findsOneWidget);
  });

  testWidgets('특별한 제주 상세에도 후기 칸(다녀온 곳이면 「후기 쓰기」로)', (tester) async {
    final api = FakeApi(
      locals: [local('o-gs', 'oreum', name: '군산', summary: '비고 280m')],
    );
    await openHome(
      tester,
      api,
      visited: MemoryVisitedStorage([const Visit('o-gs', '2026-12-01')]),
      login: FakeLoginGate(token: 'tok'),
    );
    await openFromMyList(tester);
    expect(find.byType(LocalDetailScreen), findsOneWidget);
    expect(find.text(ReviewText.writeHeading), findsOneWidget);
  });
}
