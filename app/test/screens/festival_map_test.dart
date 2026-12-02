// 홈 지도 "내 위치" — 가짜 위치를 넣어 제주 안 · 밖 · 거절일 때 지도가 어떻게 시작하는지 확인합니다.
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/controllers/my_location_controller.dart';
import 'package:jeju_hanbakwi/logic/my_location.dart';
import 'package:jeju_hanbakwi/widgets/festival_map.dart';
import 'package:jeju_hanbakwi/widgets/my_location_widgets.dart';
import 'package:latlong2/latlong.dart';

Future<void> openMap(WidgetTester tester, Locator locator) async {
  await tester.pumpWidget(MaterialApp(
    home: Scaffold(
      key: UniqueKey(), // 매번 새 지도로(앞 지도의 위치 상태를 이어 쓰지 않게)
      body: SizedBox(width: 360, height: 360, child: FestivalMap(pins: const [], onPin: (_) {}, locator: locator)),
    ),
  ));
  await tester.pumpAndSettle();
}

double zoomOf(WidgetTester tester) => MapCamera.of(tester.element(find.byType(MarkerLayer).first)).zoom;

void main() {
  testWidgets('제주 안이면 내 위치 주변으로 확대하고 파란 점을 찍는다', (tester) async {
    await openMap(tester, () async => const LocationFound(LatLng(33.4996, 126.5312)));
    expect(find.text(LocationText.near), findsOneWidget);
    expect(find.byType(MyLocationDot), findsOneWidget);
    expect(zoomOf(tester), nearZoom);
    expect(find.text('이도1동'), findsOneWidget); // 확대해서 동 이름까지 보임
  });

  testWidgets('「제주 전체」를 누르면 섬 전체로 돌아간다', (tester) async {
    await openMap(tester, () async => const LocationFound(LatLng(33.4996, 126.5312)));
    await tester.tap(find.text(LocationText.allButton));
    await tester.pumpAndSettle();
    expect(zoomOf(tester), lessThan(nearZoom));
    expect(find.text('이도1동'), findsNothing);
  });

  testWidgets('제주 밖 · 거절이면 제주 전체 그대로, 이유를 알려 준다', (tester) async {
    await openMap(tester, () async => const LocationFound(LatLng(37.5665, 126.978)));
    expect(find.text(LocationText.outside), findsOneWidget);
    expect(find.byType(MyLocationDot), findsNothing);
    expect(zoomOf(tester), lessThan(nearZoom));

    await openMap(tester, () async => const LocationDenied());
    expect(find.text(LocationText.denied), findsOneWidget);
  });

  testWidgets('거절했다가 「내 위치」를 다시 눌러 찾으면 그때 옮긴다', (tester) async {
    var answer = const LocationDenied() as LocationResult;
    await openMap(tester, () async => answer);
    expect(find.text(LocationText.denied), findsOneWidget);
    answer = const LocationFound(LatLng(33.2541, 126.5601));
    await tester.tap(find.text(LocationText.meButton));
    await tester.pumpAndSettle();
    expect(find.text(LocationText.near), findsOneWidget);
    expect(zoomOf(tester), nearZoom);
  });
}
