import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../logic/when.dart';
import '../models/festival.dart';
import '../models/weather.dart';
import 'safe_notifier.dart';

enum LoadStatus { loading, error, ready }

/// 홈과 문화생활 탭이 함께 쓰는 자료: 문화생활 전체 목록 · 날씨 · 오늘 날짜.
/// 웹은 화면마다 따로 불러오지만, 앱은 두 탭이 동시에 떠 있어서 한 번만 불러와 나눠 씁니다.
class CultureStore extends ChangeNotifier with SafeNotifier {
  CultureStore({required this.api, String Function()? clock}) : _clock = clock ?? (() => jejuToday(DateTime.now()));

  final ApiClient api;

  /// 오늘 날짜(제주 시간, "2026-12-02"). 테스트에서는 날짜를 고정해 넣습니다.
  final String Function() _clock;
  String get today => _clock();

  LoadStatus status = LoadStatus.loading;
  String? error;
  List<Festival> festivals = const [];

  /// 날씨는 덤이라 실패해도 화면은 그대로 그립니다(null 이면 날씨 안내만 빠짐).
  Weather? weather;

  /// 목록과 날씨를 함께 불러옵니다. 서버가 꺼져 있으면 status 가 error 가 되고 앱은 그대로 돌아갑니다.
  Future<void> load() async {
    status = LoadStatus.loading;
    error = null;
    notifyListeners();
    // 날씨는 기다리지 않고 따로 받아, 날씨 서비스가 느려도 목록이 먼저 보이게 합니다.
    _loadWeather();
    try {
      final items = await api.getFestivals();
      if (isDisposed) return;
      festivals = items;
      status = LoadStatus.ready;
    } on ApiException catch (e) {
      if (isDisposed) return;
      error = e.message;
      status = LoadStatus.error;
    }
    notifyListeners();
  }

  Future<void> _loadWeather() async {
    try {
      final loaded = await api.getWeather();
      if (isDisposed) return;
      weather = loaded;
      notifyListeners();
    } on ApiException {
      // 조용히 넘어갑니다.
    }
  }
}
