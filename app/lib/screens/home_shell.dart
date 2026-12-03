import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import 'culture_screen.dart';
import 'festivals_screen.dart';
import 'my_list_screen.dart';
import 'special_screen.dart';

/// 탭 네 개를 담는 틀: 홈 · 문화생활 · 특별한 제주 · 나만의 리스트(웹 머리줄 메뉴와 같은 네 곳).
/// 휴대폰은 아래 탭, 넓은 화면은 왼쪽 레일. IndexedStack 이라 탭을 오가도 스크롤 · 넘긴 카드가 그대로 남습니다.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  static const _screens = [FestivalsScreen(), CultureScreen(), SpecialScreen(), MyListScreen()];

  @override
  Widget build(BuildContext context) {
    final shell = AppScope.of(context).shell;
    final wide = MediaQuery.sizeOf(context).width >= 768;
    return ListenableBuilder(
      listenable: shell,
      builder: (context, _) {
        final body = IndexedStack(index: shell.tab, children: _screens);
        if (wide) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: shell.tab,
                  onDestinationSelected: shell.goTab,
                  labelType: NavigationRailLabelType.all,
                  destinations: const [
                    NavigationRailDestination(icon: Icon(Icons.home_outlined), label: Text(NavText.home)),
                    NavigationRailDestination(icon: Icon(Icons.style_outlined), label: Text(NavText.culture)),
                    // 한라산 느낌의 산 아이콘(웹 lucide Mountain)
                    NavigationRailDestination(icon: Icon(Icons.landscape_outlined), label: Text(NavText.special)),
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
          body: body,
          bottomNavigationBar: NavigationBar(
            selectedIndex: shell.tab,
            onDestinationSelected: shell.goTab,
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), label: NavText.home),
              NavigationDestination(icon: Icon(Icons.style_outlined), label: NavText.culture),
              NavigationDestination(icon: Icon(Icons.landscape_outlined), label: NavText.special),
              NavigationDestination(icon: Icon(Icons.favorite_border), label: NavText.myList),
            ],
          ),
        );
      },
    );
  }
}
