import 'package:flutter/material.dart';

import 'api/api_client.dart';
import 'app_scope.dart';
import 'brand.dart';
import 'controllers/culture_store.dart';
import 'controllers/favorites_controller.dart';
import 'controllers/visited_controller.dart';
import 'controllers/local_store.dart';
import 'screens/home_shell.dart';
import 'theme.dart';

/// 앱의 뿌리. api · 오늘 날짜 · 즐겨찾기 저장소를 밖에서 받으므로 테스트에서 가짜를 넣을 수 있습니다.
class JejuApp extends StatefulWidget {
  const JejuApp({super.key, required this.api, this.clock, this.favoritesStorage, this.visitedStorage});
  final ApiClient api;
  final String Function()? clock;

  /// 없으면 이 휴대폰(shared_preferences)에 저장합니다.
  final FavoritesStorage? favoritesStorage;
  final VisitedStorage? visitedStorage;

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

  @override
  void dispose() {
    _store.dispose();
    _local.dispose();
    _favorites.dispose();
    _visited.dispose();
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
      local: _local,
      child: MaterialApp(
        title: Brand.name,
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        // 탭 네 개: 홈 · 문화생활 · 특별한 제주 · 나만의 리스트. 카드 · 핀을 누르면 상세 화면을 위에 엽니다.
        home: const HomeShell(),
      ),
    );
  }
}
