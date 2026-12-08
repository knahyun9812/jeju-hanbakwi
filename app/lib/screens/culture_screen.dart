import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../controllers/culture_store.dart';
import '../controllers/festival_explorer.dart';
import '../controllers/paged_list_controller.dart';
import '../logic/festivals.dart';
import '../models/festival.dart';
import '../theme.dart';
import '../logic/deck.dart';
import '../widgets/mini_card.dart';
import '../widgets/genre_tabs.dart';
import '../widgets/load_more.dart';
import '../widgets/status_chips.dart';
import '../widgets/state_views.dart';
import 'festival_detail_screen.dart';

/// 문화생활 탭: 분야를 고르고(위 가로 줄) 그 분야 카드를 옆으로 한 장씩 넘겨 봅니다. 카드를 누르면 상세.
/// 웹 app/culture/page.tsx 와 같은 구성입니다. 고른 분야는 [ShellController.cultureGenre] 에 두어
/// 홈 3 × 3 아래 버튼 · 상세의 「← 전시·예술 카드」가 이 탭을 그 분야로 열 수 있게 합니다.
/// 카드는 상태 칩(진행 중 · 곧 시작 · 지난, 처음엔 진행 중)으로 나눠 20장씩 받습니다(GET /festivals?genre=&status=, 「더 보기」로 이어 받기).
/// 행사가 50개 넘는 달에도 지금 볼 수 있는 것부터 보이게 하려는 것. 문화공간은 늘 열려 있어 칩이 없습니다.
/// 분야 칸의 개수는 전체(CultureStore, GET /festivals/all)로 셉니다.
class CultureScreen extends StatefulWidget {
  const CultureScreen({super.key});

  @override
  State<CultureScreen> createState() => _CultureScreenState();
}

class _CultureScreenState extends State<CultureScreen> {
  FestivalExplorer? _explorer;
  ShellController? _shell;
  final _cards = PagedListController<Festival>(idOf: (f) => f.id);
  FestivalStatus _chosen = FestivalStatus.now;

  /// 칩 개수와 그 개수를 받은 분야. 칩을 바꿔도 같은 값이라(서버가 status 만 빼고 셈) 분야가 같으면 그대로 씁니다.
  (FestivalGenre, Map<FestivalStatus, int>?)? _counts;

  /// 지금 분야에서 쓰는 칩(문화공간은 칩 없이 전부라 null)
  FestivalStatus? get _status => _shell!.cultureGenre == FestivalGenre.space ? null : _chosen;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_explorer != null) return;
    final scope = AppScope.of(context);
    _explorer = FestivalExplorer(store: scope.store);
    _shell = scope.shell..addListener(_syncGenre);
    _syncGenre();
  }

  /// 탭 컨트롤러의 분야가 바뀌면(다른 화면에서 보냄) 그 분야로 거릅니다.
  /// 분야가 바뀌면 받은 카드 · cursor 를 버리고 그 분야의 첫 묶음부터 받습니다(같은 분야면 그대로).
  void _syncGenre() {
    final genre = _shell!.cultureGenre;
    if (_explorer!.filter.genre != genre) _explorer!.setCategory(genreLabel(genre));
    final api = AppScope.of(context).api;
    final status = _status;
    _cards.show(
      'genre=${genre.name}&status=${status?.name}',
      (cursor) async {
        final page = await api.getFestivalPage(genre: genre, status: status, cursor: cursor);
        _counts = (genre, page.counts);
        return page;
      },
    );
  }

  /// 칩을 바꾸면 그 상태의 첫 묶음부터 다시 받습니다.
  void _choose(FestivalStatus status) {
    _chosen = status;
    _syncGenre();
  }

  @override
  void dispose() {
    _shell?.removeListener(_syncGenre);
    _explorer?.dispose();
    _cards.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final explorer = _explorer!;
    final store = explorer.store;
    final shell = _shell!;
    return Scaffold(
      // 바탕: 홈과 같은 그라데이션(위 귤빛 → 하늘 → 아래 연초록)
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.skyGradient),
        child: SafeArea(
          child: ListenableBuilder(
            listenable: Listenable.merge([store, explorer, _cards]),
            builder: (context, _) {
              final genre = shell.cultureGenre;
              final label = genreLabel(genre);
              final ready = _cards.status == LoadStatus.ready;
              final festivals = _cards.items;
              final status = _status;
              return RefreshIndicator(
                onRefresh: () => Future.wait([store.load(), _cards.reload()]),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                  children: [
                    CenteredBody(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(CultureText.title, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 4),
                          const Text(CultureText.hint, style: TextStyle(fontSize: 14, color: AppColors.muted)),
                          const SizedBox(height: 16),
                          GenreTabs(
                            selected: genre,
                            counts: store.status == LoadStatus.ready ? explorer.genreCounts : null,
                            onSelect: shell.goCulture,
                          ),
                          const SizedBox(height: 20),
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: status == null ? CultureText.deckTitle(label) : CultureText.statusTitle(status, label),
                                ),
                                if (ready)
                                  TextSpan(
                                    text: '  ${_cards.total}곳',
                                    style: const TextStyle(color: AppColors.muted),
                                  ),
                              ],
                            ),
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.genre(genre)),
                          ),
                          if (status != null) ...[
                            const SizedBox(height: 10),
                            StatusChips(
                              selected: status,
                              color: AppColors.genre(genre),
                              counts: _counts?.$1 == genre ? _counts!.$2 : null,
                              onSelect: _choose,
                            ),
                          ],
                          const SizedBox(height: 12),
                          switch (_cards.status) {
                            LoadStatus.loading => const Padding(
                              padding: EdgeInsets.all(32),
                              child: LoadingView(message: FestivalText.loading),
                            ),
                            LoadStatus.error => ErrorView(message: FestivalText.loadError, onRetry: _cards.reload),
                            LoadStatus.ready when festivals.isEmpty => Card(
                              child: Padding(
                                padding: const EdgeInsets.all(32),
                                child: Text(
                                  status == null ? FestivalText.genreNone(label) : CultureText.statusNone(status, label),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                            // 분야 · 칩이 바뀌면 첫 장부터 다시 보이게 key 를 둘로 둡니다.
                            LoadStatus.ready => Column(
                              children: [
                                CardDeck(key: ValueKey((genre, status)), festivals: festivals, color: AppColors.genre(genre)),
                                LoadMoreButton(
                                  hasMore: _cards.hasMore,
                                  more: _cards.more,
                                  onMore: _cards.loadMore,
                                  shown: festivals.length,
                                  total: _cards.total,
                                ),
                              ],
                            ),
                          },
                          const SizedBox(height: 24),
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
      ),
    );
  }
}

/// 카드 묶음: 한 장에 작은 카드(사진 + 이름) 두 개를 위아래로 놓고 옆으로 넘깁니다. 아래 "1–2 / 32" 와 ← → 버튼
/// (웹 components/CardDeck.tsx). 자세한 것은 상세 화면에 있어서 카드는 훑어보기 좋게 작게 둡니다.
class CardDeck extends StatefulWidget {
  const CardDeck({super.key, required this.festivals, required this.color});
  final List<Festival> festivals;
  final Color color;

  @override
  State<CardDeck> createState() => _CardDeckState();
}

class _CardDeckState extends State<CardDeck> {
  PageController? _pages;
  double? _fraction;
  int _index = 0; // 몇 번째 장(두 카드 묶음)인지

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  /// 폭이 바뀌면(화면 돌림) 한 장의 비율을 다시 정합니다. 옆 카드가 살짝 보여야 넘길 수 있다는 것이 보입니다.
  PageController _controllerFor(double fraction) {
    if (_pages == null || _fraction != fraction) {
      _pages?.dispose();
      _pages = PageController(viewportFraction: fraction, initialPage: _index);
      _fraction = fraction;
    }
    return _pages!;
  }

  void _go(int index) =>
      _pages?.animateToPage(index, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) {
    final total = widget.festivals.length;
    final groups = pairs(widget.festivals);
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        // 첫 배치에서 폭이 0 으로 올 때가 있어(카드 비율을 0 으로 나눌 수 없음) 그때는 비워 둡니다.
        if (width <= 0) return const SizedBox.shrink();
        // 옆 장을 반쯤 잘라 보이지 않고 장을 통째로만. 양옆 화살표(각 48)로 「옆으로 넘길 수 있다」를 알립니다.
        // 휴대폰은 한 장, 넓은 화면은 두세 장을 나란히(웹 CardDeck 과 같음).
        final deckWidth = width - 96;
        final perView = deckWidth >= 900 ? 3 : (deckWidth >= 520 ? 2 : 1);
        final pages = _controllerFor(1 / perView);
        final lastStart = math.max(0, groups.length - perView);
        // 카드 하나 = 사진(16:9) + 이름 줄. 위아래 두 개 + 사이 간격 12. 장 사이는 좌우 6 씩
        final cardWidth = deckWidth / perView - 12;
        final cardHeight = (cardWidth - 16 - 4) * 9 / 16 + 8 + MiniCard.titleHeight + 4;
        final height = cardHeight * 2 + 12;
        Widget arrow(String tooltip, IconData icon, VoidCallback? onPressed) => IconButton(
          tooltip: tooltip,
          onPressed: onPressed,
          icon: Icon(icon),
          color: widget.color,
          style: IconButton.styleFrom(
            backgroundColor: AppColors.surface,
            side: const BorderSide(color: AppColors.line),
          ),
        );
        return Column(
          children: [
            Row(
              children: [
                arrow('이전 카드', Icons.chevron_left, _index > 0 ? () => _go(_index - 1) : null),
                SizedBox(
                  width: deckWidth,
                  height: height,
                  child: PageView.builder(
                    controller: pages,
                    itemCount: groups.length,
                    padEnds: false,
                    onPageChanged: (i) => setState(() => _index = i),
                    itemBuilder: (context, i) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final f in groups[i]) ...[
                            if (f != groups[i].first) const SizedBox(height: 12),
                            MiniCard(festival: f, onOpen: () => FestivalDetailScreen.open(context, f.id)),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                arrow('다음 카드', Icons.chevron_right, _index < lastStart ? () => _go(_index + 1) : null),
              ],
            ),
            const SizedBox(height: 4),
            Text(pairCounter(_index, total), style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        );
      },
    );
  }
}
