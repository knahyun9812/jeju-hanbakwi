import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'api/api_client.dart';
import 'app_scope.dart';
import 'brand.dart';
import 'controllers/consent_controller.dart';
import 'controllers/culture_store.dart';
import 'controllers/favorites_controller.dart';
import 'controllers/help_ai_controller.dart';
import 'controllers/login_controller.dart';
import 'controllers/plans_controller.dart';
import 'controllers/visited_controller.dart';
import 'controllers/local_store.dart';
import 'screens/home_shell.dart';
import 'theme.dart';

/// 앱의 뿌리. api · 오늘 날짜 · 즐겨찾기 저장소를 밖에서 받으므로 테스트에서 가짜를 넣을 수 있습니다.
class JejuApp extends StatefulWidget {
  const JejuApp({
    super.key,
    required this.api,
    this.clock,
    this.favoritesStorage,
    this.visitedStorage,
    this.plansStorage,
    this.loginGate,
    this.geminiKeyStorage,
    this.consentStorage,
  });
  final ApiClient api;
  final String Function()? clock;

  /// 없으면 이 휴대폰(shared_preferences)에 저장합니다.
  final FavoritesStorage? favoritesStorage;
  final VisitedStorage? visitedStorage;
  final PlansStorage? plansStorage;

  /// 없으면 Supabase 구글 로그인 · 이 휴대폰에 본인 키 저장(테스트는 가짜)
  final LoginGate? loginGate;
  final GeminiKeyStorage? geminiKeyStorage;
  final ConsentStorage? consentStorage;

  @override
  State<JejuApp> createState() => _JejuAppState();
}

class _JejuAppState extends State<JejuApp> {
  late final ShellController _shell = ShellController();
  late final CultureStore _store = CultureStore(api: widget.api, clock: widget.clock)..load();
  late final LocalStore _local = LocalStore(api: widget.api, clock: widget.clock)..load();
  late final FavoritesController _favorites = FavoritesController(
    storage: widget.favoritesStorage ?? PhoneFavoritesStorage(),
  )..load();
  late final VisitedController _visited = VisitedController(storage: widget.visitedStorage ?? PhoneVisitedStorage())
    ..load();
  late final PlansController _plans = PlansController(storage: widget.plansStorage ?? PhonePlansStorage())..load();
  late final LoginController _login = LoginController(widget.loginGate ?? SupabaseLoginGate());
  late final ConsentController _consent = ConsentController(storage: widget.consentStorage ?? PhoneConsentStorage())
    ..load();

  @override
  void dispose() {
    _store.dispose();
    _local.dispose();
    _favorites.dispose();
    _visited.dispose();
    _plans.dispose();
    _login.dispose();
    _consent.dispose();
    _shell.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      api: widget.api,
      store: _store,
      shell: _shell,
      favorites: _favorites,
      visited: _visited,
      plans: _plans,
      local: _local,
      login: _login,
      geminiKeys: widget.geminiKeyStorage ?? PhoneGeminiKeyStorage(),
      consent: _consent,
      child: MaterialApp(
        title: Brand.name,
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        // 날짜 고르는 창(갈 날 · 다녀온 날)과 기본 버튼 문구를 한국어로
        locale: const Locale('ko'),
        supportedLocales: const [Locale('ko')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        // 탭 네 개: 홈 · 문화생활 · 특별한 제주 · 나만의 리스트. 카드 · 핀을 누르면 상세 화면을 위에 엽니다.
        home: const HomeShell(),
      ),
    );
  }
}
