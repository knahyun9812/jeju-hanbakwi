import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../logic/plans.dart';

/// 갈 날을 어디에 둘지. 앱은 [PhonePlansStorage](이 휴대폰), 테스트는 메모리에 둡니다.
abstract class PlansStorage {
  Future<Map<String, String>> load();
  Future<void> save(Map<String, String> plans);
}

/// 이 휴대폰에 저장(shared_preferences). 웹과 같은 JSON 글 하나로 둡니다.
class PhonePlansStorage implements PlansStorage {
  @override
  Future<Map<String, String>> load() async => parsePlans((await SharedPreferences.getInstance()).getString(plansKey));

  @override
  Future<void> save(Map<String, String> plans) async =>
      (await SharedPreferences.getInstance()).setString(plansKey, encodePlans(plans));
}

/// 갈 날 상태: 표 · 정하기 · 지우기. 나만의 리스트 카드 아래 줄과 내 캘린더가 함께 씁니다.
/// (웹 hooks/usePlans.ts 와 같은 일, 만드는 방식은 [VisitedController] 와 같음)
class PlansController extends ChangeNotifier {
  PlansController({required this.storage});

  final PlansStorage storage;
  Map<String, String> plans = const {};

  /// 저장된 표를 읽습니다. 못 읽으면(저장소 오류) 빈 표로 두고 화면은 그대로 씁니다.
  Future<void> load() async {
    try {
      plans = await storage.load();
    } catch (_) {
      plans = const {};
    }
    notifyListeners();
  }

  /// 갈 날. 아직 안 정했으면 null
  String? dateOf(String id) => plans[id];

  Future<void> set(String id, String date) => _set(setPlan(plans, id, date));

  Future<void> clear(String id) => _set(clearPlan(plans, id));

  /// 화면은 바로 바꾸고, 저장은 뒤에서 합니다(저장에 실패해도 이번 실행 동안은 기억).
  Future<void> _set(Map<String, String> next) async {
    plans = next;
    notifyListeners();
    try {
      await storage.save(plans);
    } catch (_) {}
  }
}
