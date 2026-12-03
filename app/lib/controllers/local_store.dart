import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../logic/when.dart';
import '../models/local_place.dart';
import 'culture_store.dart' show LoadStatus;
import 'safe_notifier.dart';

/// 특별한 제주 자료(GET /local 전체 203곳)와 오늘 날짜.
/// 특별한 제주 탭과 나만의 리스트 지도가 함께 쓰므로 앱이 한 번만 불러와 나눠 씁니다(CultureStore 와 같은 방식).
class LocalStore extends ChangeNotifier with SafeNotifier {
  LocalStore({required this.api, String Function()? clock}) : _clock = clock ?? (() => jejuToday(DateTime.now()));

  final ApiClient api;

  /// 오늘 날짜(제주 시간). 부를 때마다 새로 세어, 화면을 켜 둔 채 자정을 넘겨도 장날이 낡지 않게 합니다.
  final String Function() _clock;
  String get today => _clock();

  LoadStatus status = LoadStatus.loading;
  List<LocalPlace> places = const [];

  /// 서버가 꺼져 있으면 status 가 error 가 되고 화면은 「다시 시도」를 보여 줍니다.
  Future<void> load() async {
    status = LoadStatus.loading;
    notifyListeners();
    try {
      final items = await api.getLocalPlaces();
      if (isDisposed) return;
      places = items;
      status = LoadStatus.ready;
    } on ApiException {
      if (isDisposed) return;
      status = LoadStatus.error;
    }
    notifyListeners();
  }

  /// 한 칸의 곳들(서버 순서: 이름 순, 올레길은 코스 번호 순)
  List<LocalPlace> inSection(LocalSection section) => [
    for (final p in places)
      if (p.section == section) p,
  ];
}
