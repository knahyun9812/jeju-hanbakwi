// 웹 web/src/lib/jejuArt.test.ts 와 같은 경우
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/logic/jeju_art.dart';
import 'package:jeju_hanbakwi/logic/jeju_regions.dart';
import 'package:latlong2/latlong.dart';

void main() {
  test('손그림 해안선 37곳, 한라산 · 제주시청은 섬 위, 바다 · 우도는 본섬 밖', () {
    expect(jejuCoastline, hasLength(37));
    expect(isOnIsland(hallasan), isTrue);
    expect(isOnIsland(const LatLng(33.4996, 126.5312)), isTrue);
    expect(isOnIsland(const LatLng(33.6, 126.5)), isFalse);
    expect(isOnIsland(const LatLng(33.506, 126.953)), isFalse);
  });

  test('읍면 11곳 · 동 31곳 이름표, 본섬 이름표는 섬 위', () {
    expect(regionLabels.where((l) => !l.dong), hasLength(11));
    expect(regionLabels.where((l) => l.dong), hasLength(31));
    expect(regionLabels.where((l) => l.name != '우도면' && !isOnIsland(l.at)).map((l) => l.name), isEmpty);
  });

  test('확대 전엔 동 이름을 숨기고, 확대 후엔 동지역 묶음 이름을 숨긴다', () {
    final before = visibleLabels(9).map((l) => l.text);
    expect(before, containsAll(['애월읍', '제주시 동지역']));
    expect(before, isNot(contains('노형동')));
    final after = visibleLabels(dongZoom).map((l) => l.text);
    expect(after, containsAll(['애월읍', '노형동']));
    expect(after, isNot(contains('제주시 동지역')));
  });

  test('fitZoom: 넓은 화면일수록 더 확대, 세로가 짧으면 세로에 맞춤', () {
    final phone = fitZoom(const Size(360, 360));
    final wide = fitZoom(const Size(1200, 480));
    expect(phone, greaterThan(8));
    expect(phone, lessThan(10));
    expect(wide, greaterThan(phone));
    expect(fitZoom(const Size(1200, 200)), lessThan(fitZoom(const Size(1200, 480))));
  });

  test('둥근 선: 점마다 곡선 한 조각, 마지막 조각은 첫 점으로 돌아와 닫힌다', () {
    final segs = smoothSegments(const [Offset(0, 0), Offset(10, 0), Offset(10, 10), Offset(0, 10)]);
    expect(segs, hasLength(4));
    expect(segs.last.$3, const Offset(0, 0));
    expect(segs.first.$3, const Offset(10, 0));
  });
}
