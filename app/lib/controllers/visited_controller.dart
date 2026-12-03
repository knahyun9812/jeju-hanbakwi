import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../logic/visited.dart';

/// 다녀온 기록을 어디에 둘지. 앱은 [PhoneVisitedStorage](이 휴대폰), 테스트는 메모리에 둡니다.
abstract class VisitedStorage {
  Future<List<Visit>> load();
  Future<void> save(List<Visit> visits);
}

/// 이 휴대폰에 저장(shared_preferences). 웹과 같은 JSON 글 하나로 둡니다.
class PhoneVisitedStorage implements VisitedStorage {
  @override
  Future<List<Visit>> load() async => parseVisited((await SharedPreferences.getInstance()).getString(visitedKey));

  @override
  Future<void> save(List<Visit> visits) async =>
      (await SharedPreferences.getInstance()).setString(visitedKey, encodeVisited(visits));
}

/// 다녀온 곳 상태: 기록 목록 · 다녀왔어요 · 되돌리기. 나만의 리스트 · 내 캘린더가 함께 씁니다.
/// (웹 hooks/useVisited.ts 와 같은 일)
class VisitedController extends ChangeNotifier {
  VisitedController({required this.storage});

  final VisitedStorage storage;
  List<Visit> visits = const [];

  /// 저장된 기록을 읽습니다. 못 읽으면(저장소 오류) 빈 목록으로 두고 화면은 그대로 씁니다.
  Future<void> load() async {
    try {
      visits = await storage.load();
    } catch (_) {
      visits = const [];
    }
    notifyListeners();
  }

  /// 다녀온 날. 아직 안 다녀왔으면 null
  String? dateOf(String id) {
    for (final v in visits) {
      if (v.id == id) return v.date;
    }
    return null;
  }

  Future<void> mark(String id, String date) => _set(markVisited(visits, id, date));

  Future<void> unmark(String id) => _set(unmarkVisited(visits, id));

  /// 화면은 바로 바꾸고, 저장은 뒤에서 합니다(저장에 실패해도 이번 실행 동안은 기억).
  Future<void> _set(List<Visit> next) async {
    visits = next;
    notifyListeners();
    try {
      await storage.save(visits);
    } catch (_) {}
  }
}
