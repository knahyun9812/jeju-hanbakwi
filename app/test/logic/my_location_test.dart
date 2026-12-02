// 웹 web/src/lib/myLocation.test.ts 와 같은 경우
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/logic/my_location.dart';
import 'package:latlong2/latlong.dart';

void main() {
  test('제주시청 · 서귀포 · 우도는 제주 안, 서울 · 완도는 밖', () {
    expect(isInJeju(const LatLng(33.4996, 126.5312)), isTrue);
    expect(isInJeju(const LatLng(33.2541, 126.5601)), isTrue);
    expect(isInJeju(const LatLng(33.506, 126.953)), isTrue);
    expect(isInJeju(const LatLng(37.5665, 126.978)), isFalse);
    expect(isInJeju(const LatLng(34.311, 126.755)), isFalse);
  });

  test('제주 안이면 내 위치로 확대', () {
    final view = startView(const LocationFound(LatLng(33.4996, 126.5312)));
    expect(view, isA<NearView>());
    expect((view as NearView).zoom, nearZoom);
    expect(startViewMessage(view), LocationText.near);
  });

  test('제주 밖 · 거절 · 못 찾음 · 묻는 중이면 제주 전체 + 이유', () {
    AllReason reason(LocationResult? r) => (startView(r) as AllView).reason;
    expect(reason(const LocationFound(LatLng(37.5665, 126.978))), AllReason.outside);
    expect(reason(const LocationDenied()), AllReason.denied);
    expect(reason(const LocationUnavailable()), AllReason.unavailable);
    expect(reason(null), AllReason.loading);
    expect(startViewMessage(const AllView(AllReason.outside)), LocationText.outside);
    expect(startViewMessage(const AllView(AllReason.loading)), isNull);
  });
}
