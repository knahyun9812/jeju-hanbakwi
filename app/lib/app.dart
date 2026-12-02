import 'package:flutter/material.dart';

import 'api/api_client.dart';
import 'app_scope.dart';
import 'brand.dart';
import 'controllers/culture_store.dart';
import 'screens/festivals_screen.dart';
import 'theme.dart';

/// 앱의 뿌리. api 와 오늘 날짜를 밖에서 받으므로 테스트에서 가짜 서버 · 고정 날짜를 넣을 수 있습니다.
class JejuApp extends StatefulWidget {
  const JejuApp({super.key, required this.api, this.clock});
  final ApiClient api;
  final String Function()? clock;

  @override
  State<JejuApp> createState() => _JejuAppState();
}

class _JejuAppState extends State<JejuApp> {
  late final ShellController _shell = ShellController();
  late final CultureStore _store = CultureStore(api: widget.api, clock: widget.clock)..load();

  @override
  void dispose() {
    _store.dispose();
    _shell.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      api: widget.api,
      store: _store,
      shell: _shell,
      child: MaterialApp(
        title: Brand.name,
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        // 탭 없이 첫 화면 하나(문화생활). 항목을 누를 때만 상세 화면을 위에 엽니다.
        home: const FestivalsScreen(),
      ),
    );
  }
}
