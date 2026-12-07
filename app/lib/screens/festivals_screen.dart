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
                children: [
                  // 바탕: 위 귤빛(해) → 가운데 하늘 → 아래 연초록(오름 · 땅). 화면 전체를 하나의 세상처럼 이어 줍니다.
                  DecoratedBox(
                    decoration: const BoxDecoration(gradient: AppColors.skyGradient),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                      child: CenteredBody(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const _Cover(),
                            const SizedBox(height: 16),
                            // 오늘 날씨는 표지 바로 아래(하늘 그림과 이어짐)
                            WeatherLine(weather: store.weather, today: today),
                            const SizedBox(height: 16),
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
                            // 분야 아홉 칸(3 × 3): 누르면 지도와 아래 목록이 그 분야로, 한 번 더 누르면 전체로.
                            // 옆에 걷는 사람(분야를 고르는 사람)이 섭니다.
                            _WithPerson(
                              grid: GenreGrid(
                                counts: store.status == LoadStatus.ready ? explorer.genreCounts : null,
                                selected: filter.genre,
                                onSelect: (g) => explorer.setCategory(g == filter.genre ? '전체' : genreLabel(g)),
                              ),
                              // 고른 분야가 있으면 그 분야 색 버튼으로, 없으면 먹색으로 문화생활 탭의 카드 묶음을 엽니다.
                              button: FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: filter.genre == null
                                      ? AppColors.ink
                                      : AppColors.genre(filter.genre!),
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                ),
                                onPressed: () => AppScope.of(context).shell.goCulture(filter.genre),
                                child: Text(
                                  FestivalText.deckLink(filter.genre == null ? null : genreLabel(filter.genre!)),
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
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
                            // 맨 아래 땅: 바다 · 오름 · 길 · 나무 · 팝업 가게
                            const SizedBox(height: 24),
                            const _Ground(),
                          ],
                        ),
                      ),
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
/// 뒤 오른쪽 위에 하늘 그림([CoverScene.sky]: 해 · 구름 · 팡파레)이 옅게 깔립니다(웹 app/page.tsx 의 표지와 같음).
/// 화면 전체가 하나의 세상: 맨 위 하늘 → 가운데 지도 → 3 × 3 옆 사람 → 맨 아래 땅.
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
        final skyWidth = wide ? math.min(560.0, width * 0.55) : (width + _gutter) * 0.85;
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
            // 감귤색 선 옆에 체험 카메라: 제목 「제주」의 왼쪽 위. 글자에 붙여 두어 화면 폭이 바뀌어도 겹치지 않습니다(웹과 같음).
            ExcludeSemantics(
              child: Row(
                children: [
                  Container(width: 48, height: 2, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Icon(Icons.photo_camera_outlined, size: 24, color: AppColors.genre(FestivalGenre.hobby)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            for (final (i, line) in FestivalText.coverLines.indexed)
              Text.rich(
                TextSpan(
                  text: line,
                  children: [
                    // 마지막 줄 「순간」 오른쪽에 축제 팡파레
                    if (i == FestivalText.coverLines.length - 1)
                      WidgetSpan(
                        alignment: PlaceholderAlignment.top,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: ExcludeSemantics(
                            child: Icon(
                              Icons.celebration,
                              size: wide ? 50 : 28,
                              color: AppColors.genre(FestivalGenre.festival),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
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
        // 하늘 그림은 글 뒤(먼저 그림)에, 로고 아래 높이부터. 휴대폰은 오른쪽 여백까지 닿게 합니다.
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: 30,
              right: wide ? 0 : -_gutter,
              width: skyWidth,
              child: const IgnorePointer(child: CoverScene.sky()),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(minWidth: width),
              child: text,
            ),
          ],
        );
      },
    );
  }
}

/// 분야 3 × 3 과 그 오른쪽에 3 × 3 높이만큼 나란히 선 걷는 사람([CoverScene.person]). 웹 app/page.tsx 와 같음.
class _WithPerson extends StatelessWidget {
  const _WithPerson({required this.grid, required this.button});
  final Widget grid;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 768;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(FestivalText.kindHeading, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        // 사람 칸은 폭의 28 % (넓으면 30 %), 높이는 3 × 3 에 맞춰 늘고 그림은 그 안에 맞춰 섭니다.
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: wide ? 70 : 72, child: grid),
              SizedBox(width: wide ? 24 : 12),
              // 오른쪽 칸: 맨 위에 「특별한 제주」로 가는 칸, 그 아래에 걷는 사람(웹 app/page.tsx 와 같음)
              Expanded(
                flex: wide ? 30 : 28,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _SpecialTile(),
                    const SizedBox(height: 6),
                    const Expanded(
                      child: IgnorePointer(
                        child: FittedBox(alignment: Alignment.bottomCenter, child: _PersonBox()),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        button,
      ],
    );
  }
}

/// 3 × 3 한 칸과 같은 모양의 「특별한 제주」 칸: 주황 바탕에 흰 귤 · 이름 · 화살표. 누르면 특별한 제주 탭으로 갑니다.
class _SpecialTile extends StatelessWidget {
  const _SpecialTile();

  @override
  Widget build(BuildContext context) {
    final shell = AppScope.of(context).shell;
    return Semantics(
      button: true,
      label: FestivalText.specialTileAria,
      excludeSemantics: true,
      child: Material(
        color: AppColors.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.card),
          onTap: () => shell.goTab(ShellController.specialTab),
          child: const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Column(
              children: [
                _Tangerine(size: 22),
                SizedBox(height: 4),
                Text(
                  FestivalText.specialTile,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
                ),
                Icon(Icons.arrow_forward, size: 14, color: Colors.white70),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 흰 귤: Material Icons 에 귤 그림이 없어 동그라미 테두리 + 꼭지 잎으로 그립니다.
class _Tangerine extends StatelessWidget {
  const _Tangerine({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Stack(
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Icon(Icons.circle_outlined, size: size * 0.86, color: Colors.white),
        ),
        Positioned(
          top: -size * 0.08,
          right: size * 0.1,
          child: Icon(Icons.eco, size: size * 0.45, color: Colors.white),
        ),
      ],
    ),
  );
}

/// FittedBox 안에서 크기를 정하려고 사람 그림에 기준 크기(90 × 168)를 줍니다.
class _PersonBox extends StatelessWidget {
  const _PersonBox();

  @override
  Widget build(BuildContext context) => const SizedBox(width: 90, height: 168, child: CoverScene.person());
}

/// 맨 아래 땅([CoverScene.ground]): 양옆 여백까지 꽉 채워 화면 끝에 닿게 합니다.
class _Ground extends StatelessWidget {
  const _Ground();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth + _Cover._gutter * 2;
        const ground = CoverScene.ground();
        return SizedBox(
          height: math.max(0, width / ground.aspectRatio),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: -_Cover._gutter,
                right: -_Cover._gutter,
                top: 0,
                child: const IgnorePointer(child: ground),
              ),
            ],
          ),
        );
      },
    );
  }
}
