import 'package:flutter/material.dart';

import 'api/api_client.dart';
import 'controllers/culture_store.dart';
import 'logic/when.dart';
import 'models/festival.dart';

/// 홈에서 문화생활 탭으로 "이 조건으로 보여 줘" 하고 전달하는 요청(웹의 /festivals?genre=…&when=…&indoor=1).
/// 같은 조건을 두 번 보내도 새 요청으로 보이도록 객체 자체를 비교합니다.
class FestivalsRequest {
  final FestivalGenre? genre;
  final When when;
  final bool indoorOnly;
  final String keyword;
  const FestivalsRequest({this.genre, this.when, this.indoorOnly = false, this.keyword = ''});
}

/// 탭 이동과 탭 사이 전달을 맡는 작은 컨트롤러.
class ShellController extends ChangeNotifier {
  static const homeTab = 0;
  static const festivalsTab = 1;

  int tab = homeTab;
  FestivalsRequest? festivalsRequest;

  void goTab(int index) {
    tab = index;
    notifyListeners();
  }

  /// 문화생활 탭을 주어진 조건으로 엽니다(홈의 "전시 전체 보기", "이번 주말 보기" 등).
  void goFestivals({FestivalGenre? genre, When when, bool indoorOnly = false, String keyword = ''}) {
    festivalsRequest = FestivalsRequest(genre: genre, when: when, indoorOnly: indoorOnly, keyword: keyword);
    tab = festivalsTab;
    notifyListeners();
  }
}

/// 화면 어디서든 api · 문화생활 자료 · 탭 컨트롤러를 꺼내 쓰게 해 주는 통로.
/// (provider 같은 패키지 없이 Flutter 기본 InheritedWidget 만 씁니다.)
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.api, required this.store, required this.shell, required super.child});

  final ApiClient api;
  final CultureStore store;
  final ShellController shell;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope 가 위젯 트리에 없어요.');
    return scope!;
  }

  // 안에 든 객체들은 바뀌지 않으므로 다시 그릴 필요가 없습니다(바뀐 값은 각자 ListenableBuilder 로 듣습니다).
  @override
  bool updateShouldNotify(AppScope oldWidget) => false;
}
