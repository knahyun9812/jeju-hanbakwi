import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../controllers/culture_store.dart';
import '../controllers/festival_explorer.dart';
import '../logic/festivals.dart';
import '../models/festival.dart';
import '../theme.dart';
import '../widgets/category_bar.dart';
import '../widgets/festival_card.dart';
import '../widgets/culture_map.dart';
import '../widgets/genre_grid.dart';
import '../widgets/info_site_links.dart';
import '../widgets/search_panel.dart';
import '../widgets/state_views.dart';
import '../widgets/when_bar.dart';
import 'festival_detail_screen.dart';

/// 첫 화면(= 제주 문화생활, 탭 없음): 표지(JEJU MOMENT) → 어디로 · 무엇을 · 언제 + 날씨 → 지도(고른 조건대로 핀) → 분야 아홉 칸(3 × 3)
/// → 성격 줄(꽃 · 바다 …) → 카드 목록(곧 열리는 순) → 특산품 → 정보 사이트.
/// 웹 app/page.tsx 와 같은 순서입니다. 상세의 「← 전시·예술 목록」을 누르면 그 분야로 다시 거릅니다.
class FestivalsScreen extends StatefulWidget {
  const FestivalsScreen({super.key});

  @override
  State<FestivalsScreen> createState() => _FestivalsScreenState();
}

class _FestivalsScreenState extends State<FestivalsScreen> {
  FestivalExplorer? _explorer;
  ShellController? _shell;
  FestivalsRequest? _applied;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_explorer != null) return;
    final scope = AppScope.of(context);
    _explorer = FestivalExplorer(store: scope.store);
    _shell = scope.shell..addListener(_applyRequest);
    _applyRequest();
  }

  /// 상세에서 새 요청이 왔으면 그 조건으로 다시 거릅니다(같은 요청은 한 번만).
  void _applyRequest() {
    final request = _shell!.festivalsRequest;
    if (request == null || identical(request, _applied)) return;
    _applied = request;
    _explorer!.apply(request);
  }

  @override
  void dispose() {
    _shell?.removeListener(_applyRequest);
    _explorer?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final explorer = _explorer!;
    final store = explorer.store;
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: Listenable.merge([store, explorer]),
          builder: (context, _) {
            final filter = explorer.filter;
            final today = explorer.today;
            final festivals = store.status == LoadStatus.ready ? explorer.festivals : const <Festival>[];
            return RefreshIndicator(
              onRefresh: store.load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  CenteredBody(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _Cover(),
                        const SizedBox(height: 24),
                        SearchPanel(
                          region: filter.region,
                          keyword: filter.keyword,
                          month: filter.month,
                          currentMonth: monthOf(today),
                          onRegion: explorer.setRegion,
                          onKeyword: explorer.setKeyword,
                          onMonth: explorer.setMonth,
                        ),
                        const SizedBox(height: 24),
                        WhenBar(
                          when: filter.when,
                          indoorOnly: filter.indoorOnly,
                          today: today,
                          onWhen: explorer.setWhen,
                          onIndoorOnly: explorer.setIndoorOnly,
                        ),
                        const SizedBox(height: 12),
                        WeatherLine(weather: store.weather, today: today),
                        // 고른 날(언제든이면 오늘)에 비 소식이 있으면 실내만 보기를 권합니다.
                        RainNotice(
                          weather: store.weather,
                          days: explorer.days ?? [today],
                          indoorOnly: filter.indoorOnly,
                          onIndoorOnly: explorer.setIndoorOnly,
                        ),
                        const SizedBox(height: 24),
                        // 지도: 위에서 고른 어디로 · 무엇을 · 언제 · 분야에 맞는 것만 핀으로
                        if (store.status == LoadStatus.ready) ...[
                          CultureMap(
                            festivals: festivals,
                            today: today,
                            onDetail: (id) => FestivalDetailScreen.open(context, id),
                            onGenre: (genre) => explorer.setCategory(genre == null ? '전체' : genreLabel(genre)),
                          ),
                          const SizedBox(height: 24),
                        ],
                        // 분야 아홉 칸(3 × 3): 누르면 지도와 아래 목록이 그 분야로, 한 번 더 누르면 전체로
                        const Text(
                          FestivalText.kindHeading,
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 12),
                        GenreGrid(
                          counts: store.status == LoadStatus.ready ? explorer.genreCounts : null,
                          selected: filter.genre,
                          onSelect: (g) => explorer.setCategory(g == filter.genre ? '전체' : genreLabel(g)),
                        ),
                        const SizedBox(height: 16),
                        CategoryBar(selected: explorer.category, onSelect: explorer.setCategory),
                        const SizedBox(height: 16),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: FestivalText.listTitle(
                                  explorer.category == '전체' ? null : explorer.category,
                                  filter.month,
                                  explorer.whenText,
                                ),
                              ),
                              if (store.status == LoadStatus.ready)
                                TextSpan(
                                  text: '  ${festivals.length}곳',
                                  style: const TextStyle(color: AppColors.muted),
                                ),
                            ],
                          ),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        if (explorer.days != null)
                          const Padding(
                            padding: EdgeInsets.only(top: 4),
                            child: Text(WhenText.festivalNote, style: TextStyle(fontSize: 12, color: AppColors.muted)),
                          ),
                        const SizedBox(height: 16),
                        _list(store, explorer, festivals),
                        const SizedBox(height: 32),
                        const Text(
                          FestivalText.specialtyHeading,
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 12),
                        SpecialtyRow(festivals: store.festivals),
                        const SizedBox(height: 32),
                        const InfoSiteLinks(),
                        const SizedBox(height: 16),
                        const Text(FestivalText.notice, style: TextStyle(fontSize: 12, color: AppColors.muted)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// 불러오는 중 · 오류 · 결과 없음 · 카드 목록(넓은 화면은 여러 줄)
  Widget _list(CultureStore store, FestivalExplorer explorer, List<Festival> festivals) {
    switch (store.status) {
      case LoadStatus.loading:
        return const Padding(
          padding: EdgeInsets.all(32),
          child: LoadingView(message: FestivalText.loading),
        );
      case LoadStatus.error:
        return ErrorView(message: FestivalText.loadError, onRetry: store.load);
      case LoadStatus.ready:
        if (festivals.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  // 고른 분야에 모은 행사가 아예 없으면(문화공간 등) 조건 탓이 아니라고 알려 줍니다
                  Text(
                    explorer.filter.genre != null && explorer.genreCounts[explorer.filter.genre] == 0
                        ? FestivalText.genreNone(explorer.category)
                        : FestivalText.empty,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(onPressed: explorer.reset, child: const Text('조건 지우기')),
                ],
              ),
            ),
          );
        }
        return LayoutBuilder(
          builder: (context, constraints) {
            // 폭에 맞춰 1 · 2 · 3 · 4줄 (웹의 sm:2 · lg:3 · xl:4 열과 비슷하게)
            const gap = 24.0;
            final columns = (constraints.maxWidth / 300).floor().clamp(1, 4);
            final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: 32,
              children: [
                for (final f in festivals)
                  SizedBox(
                    width: width,
                    child: FestivalCard(
                      festival: f,
                      today: explorer.today,
                      onOpen: () => FestivalDetailScreen.open(context, f.id),
                    ),
                  ),
              ],
            );
          },
        );
    }
  }
}

/// 표지: 큰 영문 제목 두 줄 · 감귤색 가는 선 · 한 줄 소개(웹 app/festivals/page.tsx 의 표지와 같음)
class _Cover extends StatelessWidget {
  const _Cover();

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 768;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        for (final word in FestivalText.coverTitle.split(' '))
          Text(
            word,
            style: TextStyle(
              fontSize: wide ? 96 : 52,
              fontWeight: FontWeight.w900,
              height: 0.9,
              letterSpacing: wide ? -4 : -2,
            ),
          ),
        const SizedBox(height: 20),
        Row(
          children: [
            Container(width: 40, height: 1, color: AppColors.primary),
            const SizedBox(width: 12),
            const Flexible(
              child: Text(FestivalText.coverSubtitle, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(FestivalText.description, style: TextStyle(fontSize: 14, color: AppColors.muted)),
      ],
    );
  }
}
