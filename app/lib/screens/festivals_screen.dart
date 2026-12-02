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
import '../widgets/info_site_links.dart';
import '../widgets/search_panel.dart';
import '../widgets/state_views.dart';
import '../widgets/when_bar.dart';

/// 제주 문화생활 탭: 소개 → 세 칸 검색판 → 언제 갈까요 · 비 소식 → 분류 줄 → 카드 목록(곧 열리는 순) → 특산품 → 정보 사이트.
/// 웹 app/festivals/page.tsx 와 같은 순서입니다. 홈에서 "전시 전체 보기" 등을 누르면 그 조건으로 열립니다.
class FestivalsScreen extends StatefulWidget {
  const FestivalsScreen({super.key, this.onOpen});

  /// 카드를 눌렀을 때. 주지 않으면 상세 화면으로 갑니다(테스트에서 바꿔 끼움).
  final void Function(BuildContext context, Festival festival)? onOpen;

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

  /// 홈에서 새 요청이 왔으면 그 조건으로 다시 거릅니다(같은 요청은 한 번만).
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

  void _open(Festival festival) {
    final onOpen = widget.onOpen;
    if (onOpen != null) onOpen(context, festival);
  }

  @override
  Widget build(BuildContext context) {
    final explorer = _explorer!;
    final store = explorer.store;
    return SafeArea(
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
                      const Text(FestivalText.eyebrow,
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.secondary)),
                      const SizedBox(height: 8),
                      const Text(FestivalText.title, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 8),
                      const Text(FestivalText.description, style: TextStyle(color: AppColors.muted)),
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
                      const SizedBox(height: 12),
                      // 고른 날(언제든이면 오늘)에 비 소식이 있으면 실내만 보기를 권합니다.
                      RainNotice(
                        weather: store.weather,
                        days: explorer.days ?? [today],
                        indoorOnly: filter.indoorOnly,
                        onIndoorOnly: explorer.setIndoorOnly,
                      ),
                      const SizedBox(height: 12),
                      CategoryBar(selected: explorer.category, onSelect: explorer.setCategory),
                      const SizedBox(height: 16),
                      Text.rich(
                        TextSpan(children: [
                          TextSpan(
                            text: FestivalText.listTitle(
                                explorer.category == '전체' ? null : explorer.category, filter.month, explorer.whenText),
                          ),
                          if (store.status == LoadStatus.ready)
                            TextSpan(text: '  ${festivals.length}곳', style: const TextStyle(color: AppColors.muted)),
                        ]),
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
                      const Text(FestivalText.specialtyHeading, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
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
    );
  }

  /// 불러오는 중 · 오류 · 결과 없음 · 카드 목록(넓은 화면은 여러 줄)
  Widget _list(CultureStore store, FestivalExplorer explorer, List<Festival> festivals) {
    switch (store.status) {
      case LoadStatus.loading:
        return const Padding(padding: EdgeInsets.all(32), child: LoadingView(message: FestivalText.loading));
      case LoadStatus.error:
        return ErrorView(message: FestivalText.loadError, onRetry: store.load);
      case LoadStatus.ready:
        if (festivals.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(children: [
                const Text(FestivalText.empty, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                OutlinedButton(onPressed: explorer.reset, child: const Text('조건 지우기')),
              ]),
            ),
          );
        }
        return LayoutBuilder(builder: (context, constraints) {
          // 폭에 맞춰 1 · 2 · 3 · 4줄 (웹의 sm:2 · lg:3 · xl:4 열과 비슷하게)
          const gap = 24.0;
          final columns = (constraints.maxWidth / 300).floor().clamp(1, 4);
          final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
          return Wrap(
            spacing: gap,
            runSpacing: 32,
            children: [
              for (final f in festivals)
                SizedBox(width: width, child: FestivalCard(festival: f, today: explorer.today, onOpen: () => _open(f))),
            ],
          );
        });
    }
  }
}
