// 홈 지도를 "내 위치 주변"으로 시작할지, "제주 전체"로 시작할지 정하는 계산(웹 lib/myLocation.ts 와 같음).
import 'package:latlong2/latlong.dart';

import '../brand.dart';
import 'jeju_art.dart';

/// 휴대폰에서 위치를 얻은 결과: found(찾음) · denied(권한 거절) · unavailable(위치 꺼짐 · 못 찾음 · 시간 초과)
sealed class LocationResult {
  const LocationResult();
}

class LocationFound extends LocationResult {
  const LocationFound(this.at);
  final LatLng at;
}

class LocationDenied extends LocationResult {
  const LocationDenied();
}

class LocationUnavailable extends LocationResult {
  const LocationUnavailable();
}

/// 내 위치 주변을 볼 때의 확대 단계. 동네 몇 곳이 한 화면에 들어오고 핀이 덜 겹칩니다.
const nearZoom = 12.0;

/// 점이 제주도(우도 · 마라도 포함) 안인지
bool isInJeju(LatLng p) {
  const b = jejuIslandBounds;
  return p.latitude >= b.south && p.latitude <= b.north && p.longitude >= b.west && p.longitude <= b.east;
}

enum AllReason { loading, outside, denied, unavailable }

/// 지도 첫 화면: 내 위치 주변(near) 또는 제주 전체(all, 이유 포함)
sealed class StartView {
  const StartView();
}

class NearView extends StartView {
  const NearView(this.at);
  final LatLng at;
  double get zoom => nearZoom;
}

class AllView extends StartView {
  const AllView(this.reason);
  final AllReason reason;
}

/// 위치 결과 → 첫 화면. 제주 안이면 내 위치로 확대, 제주 밖(여행 전)이나 모르면 제주 전체. null 은 아직 묻는 중.
StartView startView(LocationResult? location) => switch (location) {
      null => const AllView(AllReason.loading),
      LocationDenied() => const AllView(AllReason.denied),
      LocationUnavailable() => const AllView(AllReason.unavailable),
      LocationFound(:final at) when !isInJeju(at) => const AllView(AllReason.outside),
      LocationFound(:final at) => NearView(at),
    };

/// 지도 위에 한 줄로 알려 줄 말. 알릴 것이 없으면(묻는 중) null
String? startViewMessage(StartView view) => switch (view) {
      NearView() => LocationText.near,
      AllView(reason: AllReason.loading) => null,
      AllView(reason: AllReason.outside) => LocationText.outside,
      AllView(reason: AllReason.denied) => LocationText.denied,
      AllView(reason: AllReason.unavailable) => LocationText.unavailable,
    };
