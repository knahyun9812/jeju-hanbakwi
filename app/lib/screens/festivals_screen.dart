import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../controllers/culture_store.dart';
import '../controllers/festival_explorer.dart';
import '../logic/festivals.dart';
import '../models/festival.dart';
import '../theme.dart';
import '../widgets/cover_scene.dart';
import '../widgets/culture_map.dart';
import '../widgets/genre_grid.dart';
import '../widgets/search_panel.dart';
import '../widgets/state_views.dart';
import '../widgets/when_bar.dart';
import 'festival_detail_screen.dart';

/// 홈 탭: 표지(로고 JEJU MOMENT · 제주에서 보내는 특별한 순간) → 어디로 · 무엇을 · 언제 + 날씨 → 지도(고른 조건대로 핀)
/// → 분야 아홉 칸(3 × 3) → 「공연·음악」 카드 넘겨보기 버튼(문화생활 탭으로). 웹 app/page.tsx 와 같은 순서입니다.
class FestivalsScreen extends StatefulWidget {
  const FestivalsScreen({super.key});

  @override
  State<FestivalsScreen> createState() => _FestivalsScreenState();
}

class _FestivalsScreenState extends State<FestivalsScreen> {
  FestivalExplorer? _explorer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_explorer != null) return;
    final scope = AppScope.of(context);
    _explorer = FestivalExplorer(store: scope.store);
  }

  @override
  void dispose() {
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
                        // 고른 분야가 있으면 그 분야 색 버튼으로, 없으면 먹색으로 문화생활 탭의 카드 묶음을 엽니다.
                        FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: filter.genre == null ? AppColors.ink : AppColors.genre(filter.genre!),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: () => AppScope.of(context).shell.goCulture(filter.genre),
                          child: Text(
                            FestivalText.deckLink(filter.genre == null ? null : genreLabel(filter.genre!)),
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        if (store.status == LoadStatus.error) ...[
                          const SizedBox(height: 24),
                          ErrorView(message: FestivalText.loadError, onRetry: store.load),
                        ],
                        if (store.status == LoadStatus.loading) ...[
                          const SizedBox(height: 24),
                          const LoadingView(message: FestivalText.loading),
                        ],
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
}

/// 표지: 로고(JEJU MOMENT, 웹의 머리줄 자리) → 감귤색 가는 선 → 큰 한글 제목 두 줄 → 소개 두 줄.
/// 뒤에는 제주 거리 그림([CoverScene])이 바탕처럼 깔립니다. 휴대폰은 글 아래로 양옆 여백까지 꽉 채우고,
/// 넓은 화면은 오른쪽 뒤에 크게 둡니다(웹 app/page.tsx 의 표지와 같음).
class _Cover extends StatelessWidget {
  const _Cover();

  /// 바깥 ListView 의 양옆 여백. 그림은 이만큼 밖으로 넓혀 화면 끝까지 닿게 합니다.
  static const _gutter = 16.0;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 768;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final sceneWidth = wide ? math.min(640.0, width * 0.7) : width + _gutter * 2;
        final sceneHeight = sceneWidth * CoverScene.height / CoverScene.width;
        final text = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              Brand.name,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 28),
            Container(width: 48, height: 2, color: AppColors.primary),
            const SizedBox(height: 20),
            for (final line in FestivalText.coverLines)
              Text(
                line,
                style: TextStyle(
                  fontSize: wide ? 72 : 40,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                  letterSpacing: wide ? -3 : -1.5,
                ),
              ),
            const SizedBox(height: 16),
            for (final line in FestivalText.descriptionLines)
              Text(line, style: const TextStyle(fontSize: 14, color: AppColors.muted)),
          ],
        );
        return Stack(
          clipBehavior: Clip.none,
          children: [
            // 휴대폰: 글 아래에 그림 자리만큼 비워 두고(윗부분 흐림만 글에 살짝 겹침), 넓은 화면: 그림 높이만큼은 확보.
            // 첫 배치에서 폭이 0 으로 올 때도 있어 빈 자리가 음수가 되지 않게 0 에서 멈춥니다.
            Padding(
              padding: EdgeInsets.only(bottom: wide ? 0 : math.max(0, sceneHeight - 24)),
              child: ConstrainedBox(
                constraints: BoxConstraints(minWidth: width, minHeight: wide ? sceneHeight : 0),
                child: text,
              ),
            ),
            Positioned(
              left: wide ? null : -_gutter,
              right: wide ? 0 : -_gutter,
              bottom: wide ? 0 : -_gutter,
              width: wide ? sceneWidth : null,
              child: const IgnorePointer(child: CoverScene()),
            ),
          ],
        );
      },
    );
  }
}
