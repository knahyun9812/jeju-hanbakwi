import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../controllers/culture_store.dart' show LoadStatus;
import '../controllers/paged_list_controller.dart';
import '../logic/local_places.dart';
import '../models/local_place.dart';
import '../theme.dart';
import '../widgets/local_map.dart';
import '../widgets/load_more.dart';
import '../widgets/local_place_card.dart';
import '../widgets/section_chips.dart';
import '../widgets/state_views.dart';
import 'local_detail_screen.dart';

/// 특별한 제주 탭: 늘 그 자리에 있는 제주다운 곳(오일장 · 오름 · 해수욕장 · 올레길 · 향토음식 · 신화와 박물관).
/// 맨 위 여섯 칸 고르개 → (칸만의 띠) → 지도 한 장 + 카드 목록 → 자료 출처. 모든 칸이 같은 틀을 씁니다.
/// 웹 app/special/page.tsx 와 같은 구성입니다. 고른 칸은 [ShellController.specialSection] 에 두어
/// 상세의 「← 오일장」이 이 탭을 그 칸으로 열 수 있게 합니다.
/// 카드 · 지도는 서버가 칸 · 거르개로 걸러 20곳씩 나눠 줍니다(GET /local, 「더 보기」로 이어 받기, 지도엔 받은 곳만).
/// 칩 숫자 · 오늘 서는 장은 전체(LocalStore, GET /local/all)로 셉니다.
class SpecialScreen extends StatefulWidget {
  const SpecialScreen({super.key});

  @override
  State<SpecialScreen> createState() => _SpecialScreenState();
}

class _SpecialScreenState extends State<SpecialScreen> {
  /// 고른 거르개와 그 거르개를 고른 칸. 칸이 바뀌면(칩 · 상세의 「← 오일장」) 「전체」로 되돌아갑니다.
  String? _filter;
  LocalSection? _filterSection;
  ShellController? _shell;
  final _list = PagedListController<LocalPlace>(idOf: (p) => p.id);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_shell != null) return;
    _shell = AppScope.of(context).shell..addListener(_sync);
    _sync();
  }

  @override
  void dispose() {
    _shell?.removeListener(_sync);
    _list.dispose();
    super.dispose();
  }

  /// 칸 · 거르개가 바뀌면 받은 카드 · cursor 를 버리고 첫 묶음부터 받습니다(같으면 그대로).
  void _sync() {
    final section = _shell!.specialSection;
    final filter = _filterSection == section ? _filter : null;
    final api = AppScope.of(context).api;
    _list.show(
      'section=${section.name}&filter=${filter ?? ''}',
      (cursor) => api.getLocalPage(section: section, filter: filter, cursor: cursor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final local = scope.local;
    final shell = scope.shell;
    return Scaffold(
      // 바탕: 홈과 같은 그라데이션(위 귤빛 → 하늘 → 아래 연초록)
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.skyGradient),
        child: SafeArea(
          child: ListenableBuilder(
            listenable: Listenable.merge([local, shell, _list]),
            builder: (context, _) {
              final section = shell.specialSection;
              final ready = _list.status == LoadStatus.ready;
              final today = local.today;
              final filter = _filterSection == section ? _filter : null;
              final shown = _list.items;
              final label = SpecialText.sections[section.name]!;
              return RefreshIndicator(
                onRefresh: () => Future.wait([local.load(), _list.reload()]),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  children: [
                    CenteredBody(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(SpecialText.title, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 4),
                          const Text(SpecialText.hint, style: TextStyle(fontSize: 14, color: AppColors.muted)),
                          const SizedBox(height: 16),
                          SectionChips(
                            selected: section,
                            counts: local.status == LoadStatus.ready ? countBySection(local.places) : null,
                            onSelect: shell.goSpecial,
                          ),
                          const SizedBox(height: 20),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(text: label),
                                if (ready)
                                  TextSpan(
                                    text: '  ${SpecialText.count(_list.total)}',
                                    style: const TextStyle(color: AppColors.muted),
                                  ),
                              ],
                            ),
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                          ),
                          const SizedBox(height: 12),
                          ...switch (_list.status) {
                            LoadStatus.loading => const [
                              Padding(
                                padding: EdgeInsets.all(32),
                                child: LoadingView(message: SpecialText.loading),
                              ),
                            ],
                            LoadStatus.error => [ErrorView(message: SpecialText.loadError, onRetry: _list.reload)],
                            LoadStatus.ready => _sectionBody(section, shown, today, filter),
                          },
                          const SizedBox(height: 24),
                          const Text(SpecialText.notice, style: TextStyle(fontSize: 12, color: AppColors.muted)),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// 칸 하나: (칸만의 띠) → 지도 → 카드 → 칸 안내
  List<Widget> _sectionBody(LocalSection section, List<LocalPlace> shown, String today, String? filter) {
    const note = TextStyle(fontSize: 12, color: AppColors.muted);
    final filters = sectionFilters[section]!;
    final color = AppColors.local(section);
    return [
      if (section == LocalSection.market && AppScope.of(context).local.status == LoadStatus.ready) ...[
        MarketTodayBand(markets: AppScope.of(context).local.inSection(LocalSection.market), today: today),
        const SizedBox(height: 12),
      ],
      if (section == LocalSection.beach && isBeachSeason(today)) ...[
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppRadius.card)),
          child: const Text(
            SpecialText.beachSeason,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white),
          ),
        ),
        const SizedBox(height: 12),
      ],
      if (filters.isNotEmpty) ...[
        // 칸 안 거르개: 맨 앞 「전체」 + 칸마다 다른 칩(옆으로 밀기)
        Semantics(
          label: SpecialText.filterLabel,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (key, label) in [(null, SpecialText.all), for (final f in filters) (f.key, f.label)])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: filter == key,
                      selectedColor: color,
                      onSelected: (_) {
                        setState(() {
                          _filter = key;
                          _filterSection = section;
                        });
                        _sync();
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
      if (shown.isEmpty)
        const Card(
          child: Padding(
            padding: EdgeInsets.all(32),
            child: Text(
              SpecialText.empty,
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        )
      else ...[
        LocalMap(places: shown, today: today, onDetail: (id) => LocalDetailScreen.open(context, id)),
        const SizedBox(height: 4),
        const Text(SpecialText.mapHint, style: note),
        const SizedBox(height: 12),
        LocalCardGrid(places: shown, today: today, onOpen: (id) => LocalDetailScreen.open(context, id)),
        LoadMoreButton(
          hasMore: _list.hasMore,
          more: _list.more,
          onMore: _list.loadMore,
          shown: shown.length,
          total: _list.total,
        ),
      ],
      const SizedBox(height: 12),
      if (section == LocalSection.market) const Text(SpecialText.marketNote, style: note),
      if (section == LocalSection.oreum) const Text(SpecialText.oreumNote, style: note),
      if (section == LocalSection.beach) const Text(SpecialText.beachNote, style: note),
      if (section == LocalSection.olle) const Text(SpecialText.olleNote, style: note),
    ];
  }
}

/// 카드 목록: 폭에 맞춰 1 · 2 · 3줄(나만의 리스트도 씀)
class LocalCardGrid extends StatelessWidget {
  const LocalCardGrid({super.key, required this.places, required this.today, this.onOpen, this.below});
  final List<LocalPlace> places;
  final String today;
  final ValueChanged<String>? onOpen;

  /// 카드 아래에 붙일 것(나만의 리스트의 다녀왔어요 줄). 없으면 카드만
  final Widget Function(LocalPlace place)? below;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 12.0;
        final columns = (constraints.maxWidth / 340).floor().clamp(1, 3);
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final p in places)
              SizedBox(
                width: width,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LocalPlaceCard(place: p, today: today, onOpen: onOpen == null ? null : () => onOpen!(p.id)),
                    if (below != null) ...[const SizedBox(height: 8), below!(p)],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// 오일장 칸 맨 위 띠: 오늘 서는 장(곳 수는 실제 계산값). 없으면 점선 테두리로 「다음 장날을 확인하세요」.
class MarketTodayBand extends StatelessWidget {
  const MarketTodayBand({super.key, required this.markets, required this.today});
  final List<LocalPlace> markets;
  final String today;

  @override
  Widget build(BuildContext context) {
    final open = [
      for (final p in markets)
        if (isOpenToday(p, today)) p.name,
    ];
    final color = AppColors.local(LocalSection.market);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: open.isNotEmpty ? color : null,
        border: open.isNotEmpty ? null : Border.all(color: color, width: 2),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Text(
        open.isNotEmpty ? SpecialText.marketToday(open) : SpecialText.marketNone,
        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: open.isNotEmpty ? Colors.white : color),
      ),
    );
  }
}
