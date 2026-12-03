import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../models/local_place.dart';
import 'detail_controller.dart' show DetailStatus;
import 'safe_notifier.dart';

/// 특별한 제주 상세의 상태(웹 hooks/useLocalPlace 와 같은 일). GET /local/{id} 를 받고, 없으면 notFound.
/// 목록을 이미 불러왔어도 따로 받는 것은 나만의 리스트 · 앞으로의 바로가기처럼 목록 없이 열 때도 같은 화면을 쓰려고입니다.
class LocalDetailController extends ChangeNotifier with SafeNotifier {
  LocalDetailController({required this.api, required this.id});

  final ApiClient api;
  final String id;

  DetailStatus status = DetailStatus.loading;
  LocalPlace? place;

  Future<void> load() async {
    status = DetailStatus.loading;
    notifyListeners();
    try {
      final loaded = await api.getLocalPlace(id);
      if (isDisposed) return;
      place = loaded;
      status = DetailStatus.ready;
    } on ApiException catch (e) {
      if (isDisposed) return;
      status = e.isNotFound ? DetailStatus.notFound : DetailStatus.error;
    }
    notifyListeners();
  }
}
