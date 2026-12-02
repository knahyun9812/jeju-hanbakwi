import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../models/festival.dart';
import 'safe_notifier.dart';

enum DetailStatus { loading, error, notFound, ready }

enum AiStatus { loading, error, ready }

/// 문화생활 상세의 상태. 웹 hooks/useFestivalDetail 과 같은 일:
/// 상세(공식 정보 · 꿀팁)를 먼저 받고, AI 꿀팁은 몇 초 걸려서 따로 뒤이어 받습니다(상세가 AI 를 기다리지 않게).
class DetailController extends ChangeNotifier with SafeNotifier {
  DetailController({required this.api, required this.id});

  final ApiClient api;
  final String id;

  DetailStatus status = DetailStatus.loading;
  FestivalDetail? detail;
  AiStatus aiStatus = AiStatus.loading;
  AiTips? ai;

  Future<void> load() async {
    status = DetailStatus.loading;
    aiStatus = AiStatus.loading;
    notifyListeners();
    await Future.wait([_loadDetail(), _loadAi()]);
  }

  Future<void> _loadDetail() async {
    try {
      final loaded = await api.getFestivalDetail(id);
      if (isDisposed) return;
      detail = loaded;
      status = DetailStatus.ready;
    } on ApiException catch (e) {
      if (isDisposed) return;
      status = e.isNotFound ? DetailStatus.notFound : DetailStatus.error;
    }
    notifyListeners();
  }

  Future<void> _loadAi() async {
    try {
      final loaded = await api.getAiTips(id);
      if (isDisposed) return;
      ai = loaded;
      aiStatus = AiStatus.ready;
    } on ApiException {
      if (isDisposed) return;
      aiStatus = AiStatus.error;
    }
    notifyListeners();
  }
}
