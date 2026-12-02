// 홈 "제주 문화생활 지도" 일러스트(직접 그린 제주도)에 쓰는 좌표와 계산.
// 웹 web/src/lib/jejuArt.ts 를 옮긴 것입니다. 해안선 · 읍면동 경계는 자동 생성 파일 jeju_regions.dart 에 있습니다.
import 'dart:math' as math;
import 'dart:ui';

import 'package:latlong2/latlong.dart';

import 'jeju_regions.dart';

/// 지도 가운데가 벗어날 수 없는 범위 = 제주도 전체. 그림 밖은 모두 바다색이라 육지는 보이지 않습니다.
const jejuIslandBounds = (south: 33.15, west: 126.15, north: 33.57, east: 126.97);

/// 가장 크게 확대할 수 있는 단계. 그림 지도라 더 크게 보면 빈 풀밭만 넓어집니다.
const mapMaxZoom = 13.0;

/// 확대가 이 단계 이상이면 동 경계선 · 동 이름을 보여 주고, 동지역 묶음 이름은 숨깁니다.
const dongZoom = 11.0;

/// 한라산 꼭대기(백록담)
const hallasan = LatLng(33.362, 126.533);

/// 둘레의 작은 섬: 가운데와 반지름(위도 · 경도 단위)
const islets = [
  (name: '우도', center: LatLng(33.505, 126.954), radius: (lat: 0.016, lng: 0.019)),
  (name: '비양도', center: LatLng(33.409, 126.226), radius: (lat: 0.005, lng: 0.006)),
  (name: '차귀도', center: LatLng(33.309, 126.143), radius: (lat: 0.004, lng: 0.006)),
  (name: '가파도', center: LatLng(33.169, 126.272), radius: (lat: 0.006, lng: 0.007)),
  (name: '마라도', center: LatLng(33.118, 126.267), radius: (lat: 0.004, lng: 0.004)),
];

/// 물결 무늬를 놓을 바다 위 자리
const waves = [
  LatLng(33.62, 126.3),
  LatLng(33.6, 126.62),
  LatLng(33.6, 127.05),
  LatLng(33.33, 127.03),
  LatLng(33.15, 126.55),
  LatLng(33.13, 126.05),
  LatLng(33.42, 126.03),
];

/// 이름표 종류 — city: 시 이름(바다에 둠) · place: 마라도 · region: 읍면 · district: 동지역 묶음(확대하면 숨김) · dong: 동(확대해야 보임)
enum LabelKind { city, place, region, district, dong }

typedef MapLabel = ({String text, LatLng at, LabelKind kind});

/// 지도 위 이름표 전체(웹 MAP_LABELS 와 같음). 한라산 이름은 산 표시에 붙어 있어서 여기엔 없습니다.
final List<MapLabel> mapLabels = [
  (text: '제주시', at: const LatLng(33.585, 126.3), kind: LabelKind.city),
  (text: '서귀포시', at: const LatLng(33.175, 126.56), kind: LabelKind.city),
  (text: '마라도', at: const LatLng(33.1, 126.31), kind: LabelKind.place),
  (text: '제주시 동지역', at: const LatLng(33.44, 126.55), kind: LabelKind.district),
  (text: '서귀포시 동지역', at: const LatLng(33.29, 126.5), kind: LabelKind.district),
  for (final r in regionLabels) (text: r.name, at: r.at, kind: r.dong ? LabelKind.dong : LabelKind.region),
];

/// 지금 확대 단계에서 보여 줄 이름표: 확대 전엔 동 이름을 숨기고, 확대 후엔 동지역 묶음 이름을 숨깁니다.
List<MapLabel> visibleLabels(double zoom) {
  final zoomed = zoom >= dongZoom;
  return [
    for (final l in mapLabels)
      if (zoomed ? l.kind != LabelKind.district : l.kind != LabelKind.dong) l,
  ];
}

double _mercator(double lat) => math.log(math.tan(math.pi / 4 + lat * math.pi / 360));

/// 화면 크기에서 제주도 전체가 꼭 들어오는 확대 단계(가장자리 [padding] 만큼 띄움).
/// 처음 화면이자 가장 작게 볼 수 있는 단계로 씁니다. (웹은 Leaflet 의 getBoundsZoom 이 같은 계산을 합니다)
double fitZoom(Size size, {double padding = 12}) {
  const b = jejuIslandBounds;
  final width = math.max(1.0, size.width - padding * 2);
  final height = math.max(1.0, size.height - padding * 2);
  // 확대 단계 z 에서 세계 전체 너비 = 256 × 2^z 픽셀
  final byWidth = math.log(width * 360 / (256 * (b.east - b.west))) / math.ln2;
  final byHeight = math.log(height * 2 * math.pi / (256 * (_mercator(b.north) - _mercator(b.south)))) / math.ln2;
  return math.min(byWidth, byHeight);
}

/// 제주도 가운데(처음 화면의 가운데)
const jejuCenter = LatLng(33.36, 126.56);

/// 점들을 지나는 닫힌 둥근 선(캣멀-롬 곡선)을 3차 베지어 조각으로. 각 조각은 (조절점1, 조절점2, 끝점).
/// 웹 smoothPath 와 같은 계산이라 앱과 웹의 섬 모양이 같습니다.
List<(Offset, Offset, Offset)> smoothSegments(List<Offset> points) {
  final n = points.length;
  Offset at(int i) => points[(i % n + n) % n];
  return [
    for (var i = 0; i < n; i++)
      (
        at(i) + (at(i + 1) - at(i - 1)) / 6,
        at(i + 1) - (at(i + 2) - at(i)) / 6,
        at(i + 1),
      ),
  ];
}

/// 점이 손그림 해안선 안(본섬 위)에 있는지
bool isOnIsland(LatLng p) {
  var inside = false;
  for (var i = 0, j = jejuCoastline.length - 1; i < jejuCoastline.length; j = i++) {
    final a = jejuCoastline[i], b = jejuCoastline[j];
    if ((a.latitude > p.latitude) != (b.latitude > p.latitude) &&
        p.longitude < (b.longitude - a.longitude) * (p.latitude - a.latitude) / (b.latitude - a.latitude) + a.longitude) {
      inside = !inside;
    }
  }
  return inside;
}
