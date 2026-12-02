import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../controllers/culture_store.dart';
import '../theme.dart';
import '../widgets/culture_highlights.dart';
import '../widgets/culture_map.dart';
import '../widgets/info_site_links.dart';
import '../widgets/state_views.dart';
import '../widgets/weather_strip.dart';
import 'festival_detail_screen.dart';

/// 홈: 인사 + 소개 + 검색 + 날씨 띠 → 제주 문화생활 지도 → 분야별로 보기 → 공식 정보 사이트 → 안내 카드.
/// 웹 app/page.tsx 와 같은 순서입니다. (웹의 테마 칩은 아직 눌러도 아무 데도 가지 않아 앱에는 넣지 않았습니다)
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final store = scope.store;
    final shell = scope.shell;
    return SafeArea(
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) => RefreshIndicator(
          onRefresh: store.load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              CenteredBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(Brand.greeting, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    const Text(Brand.description, style: TextStyle(color: AppColors.muted)),
                    const SizedBox(height: 16),
                    // 웹의 검색창은 아직 아무 데도 가지 않지만, 앱에서는 검색어를 들고 문화생활 탭으로 갑니다.
                    SearchPill(
                      controller: _search,
                      hint: Brand.searchHint,
                      onSubmitted: (q) => shell.goFestivals(keyword: q.trim()),
                    ),
                    const SizedBox(height: 16),
                    WeatherStrip(
                      weather: store.weather,
                      today: store.today,
                      onRainy: () => shell.goFestivals(when: 'today', indoorOnly: true),
                      onWeekend: () => shell.goFestivals(when: 'weekend'),
                    ),
                    const SizedBox(height: 32),
                    _MapSection(store: store, shell: shell),
                    const SizedBox(height: 32),
                    const InfoSiteLinks(),
                    const SizedBox(height: 20),
                    _PromoCard(onTap: () => shell.goFestivals()),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 홈의 "제주 문화생활 지도": 지도(widgets/culture_map.dart, 모든 행사) → 분야별로 보기(아홉 칸 3 × 3).
/// (웹 components/FestivalMapSection.tsx)
class _MapSection extends StatelessWidget {
  const _MapSection({required this.store, required this.shell});
  final CultureStore store;
  final ShellController shell;

  @override
  Widget build(BuildContext context) {
    final today = store.today;
    // 서버에서 받기 전 · 실패하면 지도 대신 안내. 서버가 꺼져 있어도 홈 화면은 그대로 열립니다.
    return switch (store.status) {
      LoadStatus.loading => const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(FestivalText.mapHeading, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          Padding(padding: EdgeInsets.all(32), child: LoadingView(message: FestivalText.loading)),
        ]),
      LoadStatus.error => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text(FestivalText.mapHeading, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ErrorView(message: FestivalText.loadError, onRetry: store.load),
        ]),
      LoadStatus.ready => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CultureMap(
              festivals: store.festivals,
              today: today,
              onDetail: (id) => FestivalDetailScreen.open(context, id),
              onGenre: (genre) => shell.goFestivals(genre: genre),
            ),
            const SizedBox(height: 16),
            CultureHighlights(
              festivals: store.festivals,
              today: today,
              onOpen: (f) => FestivalDetailScreen.open(context, f.id),
              onGenre: (genre) => shell.goFestivals(genre: genre),
            ),
          ],
        ),
    };
  }
}

/// 홈에서 문화생활 탭으로 이어 주는 안내 카드(웹 components/PromoCard.tsx)
class _PromoCard extends StatelessWidget {
  const _PromoCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              child: const Icon(Icons.celebration, color: AppColors.primary),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(FestivalText.promoTitle, style: TextStyle(fontWeight: FontWeight.w700)),
                Text(FestivalText.promoBody, style: TextStyle(fontSize: 14, color: AppColors.muted)),
              ]),
            ),
            const SizedBox(width: 8),
            const Text('${FestivalText.nav} 보기',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.secondary)),
          ]),
        ),
      ),
    );
  }
}
