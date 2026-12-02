import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../logic/my_location.dart';
import 'safe_notifier.dart';

/// 위치를 얻는 방법. 테스트에서는 가짜(정해진 위치 · 거절)를 넣습니다.
typedef Locator = Future<LocationResult> Function();

/// 휴대폰에 지금 위치를 묻습니다. 처음엔 "위치 허용?" 창이 뜨고, 거절해도 지도는 제주 전체로 그대로 보입니다.
/// 위치는 이 화면 안에서만 쓰고 서버로 보내지 않습니다. 어떤 실패도 앱을 멈추지 않게 결과로 바꿔 돌려줍니다.
Future<LocationResult> deviceLocation() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return const LocationUnavailable();
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      return const LocationDenied();
    }
    final p = await Geolocator.getCurrentPosition(locationSettings: _settings());
    return LocationFound(LatLng(p.latitude, p.longitude));
  } catch (_) {
    return const LocationUnavailable(); // 시간 초과 · 위치 기능 없음(테스트 · 데스크톱) 등
  }
}

/// 동네 정도만 알면 되어서 정확도는 낮게(배터리 아낌), 8초 안에 못 찾으면 포기합니다.
/// 안드로이드는 구글 위치 서비스 대신 휴대폰 기본 위치(LocationManager)를 씁니다.
/// 구글 쪽을 쓰면 "위치 정확도 켜기" 동의 창이 「내 위치」를 누를 때마다 뜨기 때문입니다.
LocationSettings _settings() {
  const limit = Duration(seconds: 8);
  if (defaultTargetPlatform == TargetPlatform.android) {
    return AndroidSettings(accuracy: LocationAccuracy.low, timeLimit: limit, forceLocationManager: true);
  }
  return const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: limit);
}

/// 홈 지도의 "내 위치" 상태. location 이 null 이면 아직 묻는 중입니다.
class MyLocationController extends ChangeNotifier with SafeNotifier {
  MyLocationController({Locator? locator}) : _locator = locator ?? deviceLocation;

  final Locator _locator;
  LocationResult? location;

  /// 지금 위치로 정한 첫 화면(내 위치 주변 · 제주 전체)
  StartView get view => startView(location);

  /// 위치를 (다시) 물어 결과를 저장하고 돌려줍니다.
  Future<LocationResult> locate() async {
    final result = await _locator();
    if (isDisposed) return result;
    location = result;
    notifyListeners();
    return result;
  }
}
