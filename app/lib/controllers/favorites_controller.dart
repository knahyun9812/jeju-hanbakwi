import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../logic/favorites.dart';

/// 즐겨찾기 id 를 어디에 둘지. 앱은 [PhoneFavoritesStorage](이 휴대폰), 테스트는 메모리에 둡니다.
abstract class FavoritesStorage {
  Future<List<String>> load();
  Future<void> save(List<String> ids);
}

/// 이 휴대폰에 저장(shared_preferences). 로그인 없이 쓰는 대신 다른 기기와는 리스트가 따로입니다.
class PhoneFavoritesStorage implements FavoritesStorage {
  @override
  Future<List<String>> load() async => (await SharedPreferences.getInstance()).getStringList(favoritesKey) ?? [];

  @override
  Future<void> save(List<String> ids) async => (await SharedPreferences.getInstance()).setStringList(favoritesKey, ids);
}

/// 나만의 리스트(즐겨찾기) 상태: 담은 id 목록 · 담기/빼기. 카드 · 상세 · 나만의 리스트 탭이 함께 씁니다.
/// (웹 hooks/useFavorites.ts 와 같은 일)
class FavoritesController extends ChangeNotifier {
  FavoritesController({required this.storage});

  final FavoritesStorage storage;
  List<String> ids = const [];

  /// 저장된 목록을 읽습니다. 못 읽으면(저장소 오류) 빈 목록으로 두고 화면은 그대로 씁니다.
  Future<void> load() async {
    try {
      ids = await storage.load();
    } catch (_) {
      ids = const [];
    }
    notifyListeners();
  }

  bool has(String id) => ids.contains(id);

  /// 화면은 바로 바꾸고, 저장은 뒤에서 합니다(저장에 실패해도 이번 실행 동안은 기억).
  Future<void> toggle(String id) async {
    ids = toggleFavorite(ids, id);
    notifyListeners();
    try {
      await storage.save(ids);
    } catch (_) {}
  }
}
