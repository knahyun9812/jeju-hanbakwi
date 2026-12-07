import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../controllers/help_ai_controller.dart';
import '../controllers/help_bot_controller.dart';
import '../widgets/help_bot.dart';
import '../widgets/tangerine_icon.dart';
import 'culture_screen.dart';
import 'festivals_screen.dart';
import 'my_list_screen.dart';
import 'special_screen.dart';

/// 탭 네 개를 담는 틀: 홈 · 문화생활 · 특별한 제주 · 나만의 리스트(웹 머리줄 메뉴와 같은 네 곳).
/// 휴대폰은 아래 탭, 넓은 화면은 왼쪽 레일. IndexedStack 이라 탭을 오가도 스크롤 · 넘긴 카드가 그대로 남습니다.
/// 오른쪽 아래 도움말 챗봇 버튼은 네 탭 모두에 떠 있고, 대화는 탭을 오가도 남습니다.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _screens = [FestivalsScreen(), CultureScreen(), SpecialScreen(), MyListScreen()];

  final _help = HelpBotController();

  /// AI 결과는 같은 대화 줄에 쌓습니다. AppScope 가 필요해 처음 그릴 때 만듭니다.
  late final _ai = HelpAiController(
    api: AppScope.of(context).api,
    login: AppScope.of(context).login,
    keys: AppScope.of(context).geminiKeys,
    onTurn: _help.choose,
  );

  @override
  void dispose() {
    _ai.dispose();
    _help.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final helpButton = HelpBotButton(controller: _help, ai: _ai);
    final shell = AppScope.of(context).shell;
    final wide = MediaQuery.sizeOf(context).width >= 768;
    return ListenableBuilder(
      listenable: shell,
      builder: (context, _) {
        final body = IndexedStack(index: shell.tab, children: _screens);
        if (wide) {
          return Scaffold(
            floatingActionButton: helpButton,
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: shell.tab,
                  onDestinationSelected: shell.goTab,
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(icon: Icon(Icons.home_outlined), label: Text(NavText.home)),
                    NavigationRailDestination(icon: Icon(Icons.style_outlined), label: Text(NavText.culture)),
                    // 제주 귤 아이콘(웹 lucide Citrus)
                    NavigationRailDestination(icon: TangerineIcon(), label: Text(NavText.special)),
                    NavigationRailDestination(icon: Icon(Icons.favorite_border), label: Text(NavText.myList)),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: body),
              ],
            ),
          );
        }
        return Scaffold(
          floatingActionButton: helpButton,
          body: body,
          bottomNavigationBar: NavigationBar(
            selectedIndex: shell.tab,
            onDestinationSelected: shell.goTab,
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), label: NavText.home),
              NavigationDestination(icon: Icon(Icons.style_outlined), label: NavText.culture),
              NavigationDestination(icon: TangerineIcon(), label: NavText.special),
              NavigationDestination(icon: Icon(Icons.favorite_border), label: NavText.myList),
            ],
          ),
        );
      },
    );
  }
}
