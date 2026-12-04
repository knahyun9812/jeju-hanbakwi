import 'package:flutter/material.dart';

import 'api/api_client.dart';
import 'controllers/consent_controller.dart';
import 'controllers/culture_store.dart';
import 'controllers/favorites_controller.dart';
import 'controllers/help_ai_controller.dart';
import 'controllers/login_controller.dart';
import 'controllers/plans_controller.dart';
import 'controllers/visited_controller.dart';
import 'controllers/local_store.dart';
import 'models/festival.dart';
import 'models/local_place.dart';

/// 탭 이동을 맡는 작은 컨트롤러: 홈 · 문화생활 · 특별한 제주 · 나만의 리스트(웹의 머리줄 메뉴 /, /culture, /special, /my).
/// 홈 3 × 3 아래 버튼 · 지도 핀 · 상세의 「← 공연·음악 카드」가 [goCulture] 로 문화생활 탭을 그 분야로 엽니다.
class ShellController extends ChangeNotifier {
  static const homeTab = 0;
  static const cultureTab = 1;
  static const specialTab = 2;
  static const myTab = 3; // 나만의 리스트는 맨 오른쪽 자리를 지킵니다(기획 4절)

  int tab = homeTab;

  /// 문화생활 탭에서 보여 줄 분야(웹의 /culture?genre=…). 처음엔 전시·예술.
  FestivalGenre cultureGenre = FestivalGenre.art;

  void goTab(int index) {
    tab = index;
    notifyListeners();
  }

  /// 문화생활 탭을 그 분야로 엽니다(분야를 주지 않으면 지금 분야 그대로).
  void goCulture([FestivalGenre? genre]) {
    if (genre != null) cultureGenre = genre;
    tab = cultureTab;
    notifyListeners();
  }

  /// 특별한 제주 탭에서 보여 줄 칸(웹의 /special?section=…). 처음엔 날마다 달라지는 오일장.
  LocalSection specialSection = LocalSection.market;

  /// 특별한 제주 탭을 그 칸으로 엽니다(상세의 「← 오일장」 · 칩).
  void goSpecial([LocalSection? section]) {
    if (section != null) specialSection = section;
    tab = specialTab;
    notifyListeners();
  }
}

/// 화면 어디서든 api · 문화생활 자료 · 즐겨찾기 · 탭 컨트롤러를 꺼내 쓰게 해 주는 통로.
/// (provider 같은 패키지 없이 Flutter 기본 InheritedWidget 만 씁니다.)
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.api,
    required this.store,
    required this.shell,
    required this.favorites,
    required this.visited,
    required this.plans,
    required this.local,
    required this.login,
    required this.geminiKeys,
    required this.consent,
    required super.child,
  });

  final ApiClient api;
  final CultureStore store;
  final ShellController shell;
  final FavoritesController favorites;

  /// 다녀온 곳 기록(나만의 리스트 · 내 캘린더가 함께 씀)
  final VisitedController visited;

  /// 갈 날(나만의 리스트 카드 아래 줄 · 내 캘린더가 함께 씀)
  final PlansController plans;

  /// 특별한 제주 자료(특별한 제주 탭 · 나만의 리스트가 함께 씀)
  final LocalStore local;

  /// 구글 로그인(도움말 AI 질문에만 씀)
  final LoginController login;

  /// 도움말 AI 의 본인 Gemini 키 저장소(이 휴대폰)
  final GeminiKeyStorage geminiKeys;

  /// 개인정보 수집 · 이용 동의(구글 로그인 전에 확인)
  final ConsentController consent;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope 가 위젯 트리에 없어요.');
    return scope!;
  }

  // 안에 든 객체들은 바뀌지 않으므로 다시 그릴 필요가 없습니다(바뀐 값은 각자 ListenableBuilder 로 듣습니다).
  @override
  bool updateShouldNotify(AppScope oldWidget) => false;
}
