import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../controllers/culture_store.dart';
import '../logic/favorites.dart';
import '../logic/local_places.dart' show localPins;
import '../theme.dart';
import '../widgets/culture_map.dart';
import '../widgets/deck_card.dart';
import '../widgets/state_views.dart';
import 'festival_detail_screen.dart';
import 'local_detail_screen.dart';
import 'special_screen.dart' show LocalCardGrid;

/// 나만의 리스트 탭: 하트를 누른 문화생활 · 특별한 제주를 담은 순서대로(최근 것이 위) 큰 카드로 보여 줍니다(웹 app/my/page.tsx).
/// 목록 위에는 담은 곳만 핀으로 꽂은 지도를 두어 어디에 있는지 한눈에 봅니다(홈 지도와 같은 [CultureMap]).
/// 저장은 이 휴대폰에만 합니다. 끝나서 서버 목록에서 빠진 것은 몇 곳인지만 알려 줍니다.
class MyListScreen extends StatelessWidget {
  const MyListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final store = scope.store;
    final favorites = scope.favorites;
    final local = scope.local;
    return Scaffold(
      // 바탕: 홈과 같은 그라데이션(위 귤빛 → 하늘 → 아래 연초록)
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.skyGradient),
        child: SafeArea(
          child: ListenableBuilder(
            listenable: Listenable.merge([store, favorites, local]),
            builder: (context, _) {
              final picked = pickFavorites(store.festivals, favorites.ids);
              final localPicked = pickLocalFavorites(local.places, favorites.ids);
              // 특별한 제주를 다 불러온 뒤에만 셉니다(못 불러왔으면 그쪽 담은 곳을 "끝나서 빠짐"으로 잘못 셈)
              final gone = local.status == LoadStatus.ready
                  ? favorites.ids.length - picked.length - localPicked.length
                  : 0;
              final total = picked.length + localPicked.length;
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  CenteredBody(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(MyListText.title, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 4),
                        const Text(MyListText.hint, style: TextStyle(fontSize: 14, color: AppColors.muted)),
                        const SizedBox(height: 16),
                        switch (store.status) {
                          LoadStatus.loading => const Padding(
                            padding: EdgeInsets.all(32),
                            child: LoadingView(message: FestivalText.loading),
                          ),
                          LoadStatus.error => ErrorView(message: FestivalText.loadError, onRetry: store.load),
                          LoadStatus.ready when total == 0 => Card(
                            child: Padding(
                              padding: const EdgeInsets.all(32),
                              child: Column(
                                children: [
                                  const Icon(Icons.favorite_border, size: 40, color: AppColors.muted),
                                  const SizedBox(height: 12),
                                  const Text(
                                    MyListText.empty,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 16),
                                  FilledButton(
                                    onPressed: () => scope.shell.goTab(ShellController.cultureTab),
                                    child: const Text(MyListText.browse),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          LoadStatus.ready => Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                '${MyListText.count} $total곳',
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 12),
                              CultureMap(
                                festivals: picked,
                                today: store.today,
                                onDetail: (id) => FestivalDetailScreen.open(context, id),
                                // 공연장 핀의 「목록으로」는 문화생활 탭을 그 분야로 엽니다
                                onGenre: scope.shell.goCulture,
                                heading: MyListText.mapHeading,
                                hint: MyListText.mapHint,
                                // 담은 특별한 제주도 같은 지도에 칸 색 핀으로
                                extraPins: localPins(localPicked, local.today),
                                onLocal: (id) => LocalDetailScreen.open(context, id),
                              ),
                              const SizedBox(height: 24),
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  // 폭에 맞춰 1 · 2 · 3줄
                                  const gap = 16.0;
                                  final columns = (constraints.maxWidth / 340).floor().clamp(1, 3);
                                  final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
                                  return Wrap(
                                    spacing: gap,
                                    runSpacing: gap,
                                    children: [
                                      for (final f in picked)
                                        SizedBox(
                                          width: width,
                                          child: DeckCard(
                                            festival: f,
                                            onOpen: () => FestivalDetailScreen.open(context, f.id),
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              ),
                              if (localPicked.isNotEmpty) ...[
                                const SizedBox(height: 24),
                                Text(
                                  '${SpecialText.localHeading} ${localPicked.length}곳',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                                ),
                                const SizedBox(height: 12),
                                LocalCardGrid(
                                  places: localPicked,
                                  today: local.today,
                                  onOpen: (id) => LocalDetailScreen.open(context, id),
                                ),
                              ],
                            ],
                          ),
                        },
                        if (store.status == LoadStatus.ready && gone > 0) ...[
                          const SizedBox(height: 12),
                          Text(MyListText.gone(gone), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                        ],
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
