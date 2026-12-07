import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../controllers/culture_store.dart';
import '../logic/calendar.dart' show CalendarInput, CalendarPlace;
import '../logic/favorites.dart';
import '../logic/local_places.dart' show localPins;
import '../logic/visited.dart';
import '../models/festival.dart';
import '../models/local_place.dart';
import '../theme.dart';
import '../widgets/culture_map.dart';
import '../widgets/deck_card.dart';
import '../widgets/my_calendar.dart';
import '../widgets/state_views.dart';
import '../widgets/visit_bar.dart';
import 'festival_detail_screen.dart';
import 'local_detail_screen.dart';
import 'special_screen.dart' show LocalCardGrid;

/// 나만의 리스트 탭: 하트를 누른 문화생활 · 특별한 제주를 담은 순서대로(최근 것이 위) 큰 카드로 보여 줍니다(웹 app/my/page.tsx).
/// 위의 두 칸으로 「가고 싶은 곳(하트)」과 「다녀온 곳(날짜와 함께 기록)」을 나눠 봅니다.
/// 칸마다 담은 곳만 핀으로 꽂은 지도를 두어 어디에 있는지 한눈에 봅니다(홈 지도와 같은 [CultureMap]).
/// 제목 옆 「목록 / 캘린더」로 내 캘린더([MyCalendar])를 엽니다: 행사 기간 · 갈 날 · 다녀온 날을 한 달에 모아 봅니다.
/// 저장은 이 휴대폰에만 합니다. 끝나서 서버 목록에서 빠진 것은 몇 곳인지만 알려 줍니다.
class MyListScreen extends StatefulWidget {
  const MyListScreen({super.key});

  @override
  State<MyListScreen> createState() => _MyListScreenState();
}

class _MyListScreenState extends State<MyListScreen> {
  /// 지금 보는 칸: false 가고 싶은 곳, true 다녀온 곳
  bool _visitedTab = false;

  /// 보는 방식: false 목록, true 캘린더
  bool _calendarView = false;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final store = scope.store;
    final favorites = scope.favorites;
    final visited = scope.visited;
    return Scaffold(
      // 바탕: 홈과 같은 그라데이션(위 귤빛 → 하늘 → 아래 연초록)
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.skyGradient),
        child: SafeArea(
          child: ListenableBuilder(
            listenable: Listenable.merge([store, favorites, visited, scope.plans, scope.local]),
            builder: (context, _) {
              final wish = wishIds(favorites.ids, visited.visits);
              final empty = favorites.ids.isEmpty && visited.visits.isEmpty;
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                children: [
                  CenteredBody(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                MyListText.title,
                                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
                              ),
                            ),
                            if (!empty && store.status == LoadStatus.ready)
                              SegmentedButton<bool>(
                                segments: const [
                                  ButtonSegment(value: false, label: Text(MyListText.viewList)),
                                  ButtonSegment(value: true, label: Text(MyListText.viewCalendar)),
                                ],
                                selected: {_calendarView},
                                showSelectedIcon: false,
                                style: const ButtonStyle(visualDensity: VisualDensity.compact),
                                onSelectionChanged: (v) => setState(() => _calendarView = v.first),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(MyListText.hint, style: TextStyle(fontSize: 14, color: AppColors.muted)),
                        const SizedBox(height: 16),
                        if (empty)
                          Card(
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
                          )
                        else
                          switch (store.status) {
                            LoadStatus.loading => const Padding(
                              padding: EdgeInsets.all(32),
                              child: LoadingView(message: FestivalText.loading),
                            ),
                            LoadStatus.error => ErrorView(message: FestivalText.loadError, onRetry: store.load),
                            LoadStatus.ready when _calendarView => _CalendarView(wish: wish),
                            LoadStatus.ready => Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    for (final (isVisited, label, count) in [
                                      (false, MyListText.wishTab, wish.length),
                                      (true, MyListText.visitedTab, visited.visits.length),
                                    ])
                                      ChoiceChip(
                                        label: Text('$label $count'),
                                        selected: _visitedTab == isVisited,
                                        onSelected: (_) => setState(() => _visitedTab = isVisited),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                if (_visitedTab && visited.visits.isEmpty)
                                  const Card(
                                    child: Padding(
                                      padding: EdgeInsets.all(24),
                                      child: Text(MyListText.visitedEmpty, textAlign: TextAlign.center),
                                    ),
                                  )
                                else
                                  _PlaceList(
                                    key: ValueKey(_visitedTab),
                                    ids: _visitedTab ? [for (final v in visited.visits) v.id] : wish,
                                    visitedTab: _visitedTab,
                                  ),
                              ],
                            ),
                          },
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

/// 한 칸(가고 싶은 곳 / 다녀온 곳)의 지도 + 카드 목록. 카드마다 아래에 다녀왔어요 · 되돌리기 줄을 붙입니다.
class _PlaceList extends StatelessWidget {
  const _PlaceList({super.key, required this.ids, required this.visitedTab});
  final List<String> ids;
  final bool visitedTab;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final store = scope.store;
    final local = scope.local;
    final favorites = scope.favorites;
    final visited = scope.visited;
    final plans = scope.plans;
    final List<Festival> picked = pickFavorites(store.festivals, ids);
    final List<LocalPlace> localPicked = pickLocalFavorites(local.places, ids);
    final total = picked.length + localPicked.length;
    // 특별한 제주를 다 불러온 뒤에만 셉니다(못 불러왔으면 그쪽 담은 곳을 "끝나서 빠짐"으로 잘못 셈)
    final gone = local.status == LoadStatus.ready ? ids.length - total : 0;

    // [onReview]: 다녀온 곳 카드에만 「후기 쓰기」(상세의 후기 칸으로 이동)
    Widget bar(String id, String name, VoidCallback onReview) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VisitBar(
          name: name,
          today: store.today,
          visitedOn: visited.dateOf(id),
          onVisit: (date) => visited.mark(id, date),
          // 되돌리면 가고 싶은 곳으로 돌아가도록, 그사이 하트를 뺐더라도 다시 담습니다.
          onUndo: () {
            visited.unmark(id);
            if (!favorites.has(id)) favorites.toggle(id);
          },
          planOn: plans.dateOf(id),
          onPlan: (date) => plans.set(id, date),
          onClearPlan: () => plans.clear(id),
        ),
        if (visitedTab)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: onReview,
              icon: const Icon(Icons.rate_review_outlined, size: 18),
              label: const Text(ReviewText.writeButton),
            ),
          ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${visitedTab ? MyListText.visitedTab : MyListText.wishTab} $total곳',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        if (total > 0) ...[
          CultureMap(
            festivals: picked,
            today: store.today,
            onDetail: (id) => FestivalDetailScreen.open(context, id),
            // 공연장 핀의 「목록으로」는 문화생활 탭을 그 분야로 엽니다
            onGenre: scope.shell.goCulture,
            heading: visitedTab ? MyListText.visitedMapHeading : MyListText.mapHeading,
            hint: visitedTab ? MyListText.visitedMapHint : MyListText.mapHint,
            // 담은 특별한 제주도 같은 지도에 칸 색 핀으로
            extraPins: localPins(localPicked, local.today),
            onLocal: (id) => LocalDetailScreen.open(context, id),
          ),
          const SizedBox(height: 24),
        ],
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DeckCard(festival: f, onOpen: () => FestivalDetailScreen.open(context, f.id)),
                        const SizedBox(height: 8),
                        bar(f.id, f.name, () => FestivalDetailScreen.open(context, f.id, toReviews: true)),
                      ],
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
            below: (p) => bar(p.id, p.name, () => LocalDetailScreen.open(context, p.id, toReviews: true)),
          ),
        ],
        if (gone > 0) ...[
          const SizedBox(height: 12),
          Text(MyListText.gone(gone), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
        ],
      ],
    );
  }
}

/// 내 캘린더에 넘길 곳(이름 · 기간)을 담은 행사 · 특별한 제주에서 모읍니다. 목록의 곳을 누르면 그 상세로.
class _CalendarView extends StatelessWidget {
  const _CalendarView({required this.wish});
  final List<String> wish;

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final visits = scope.visited.visits;
    // 담았거나 다녀온 곳 모두(겹치는 id 는 한 번만)
    final ids = {...scope.favorites.ids, for (final v in visits) v.id}.toList();
    final picked = pickFavorites(scope.store.festivals, ids);
    final localPicked = pickLocalFavorites(scope.local.places, ids);
    final festivalIds = {for (final f in picked) f.id};
    return MyCalendar(
      input: CalendarInput(
        places: [
          for (final f in picked) CalendarPlace(f.id, f.name, f.dates),
          for (final p in localPicked) CalendarPlace(p.id, p.name),
        ],
        wish: wish,
        plans: scope.plans.plans,
        visits: visits,
      ),
      today: scope.store.today,
      onOpen: (id) =>
          festivalIds.contains(id) ? FestivalDetailScreen.open(context, id) : LocalDetailScreen.open(context, id),
    );
  }
}
