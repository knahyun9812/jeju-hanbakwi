import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../controllers/culture_store.dart';
import '../logic/culture.dart';
import '../logic/festival_map.dart';
import '../logic/festivals.dart';
import '../models/festival.dart';
import '../theme.dart';
import '../widgets/culture_highlights.dart';
import '../widgets/festival_map.dart';
import '../widgets/info_site_links.dart';
import '../widgets/open_link.dart';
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

/// "제주 문화생활 지도": 제목 · 범례(색 = 시기, 모양 = 축제/날짜가 정해진 것) → 지도 → 출처 안내 → 분야별로 보기.
/// (웹 components/FestivalMapSection.tsx)
class _MapSection extends StatelessWidget {
  const _MapSection({required this.store, required this.shell});
  final CultureStore store;
  final ShellController shell;

  static const _legend = [(PinStatus.now, '이번 달'), (PinStatus.soon, '다음 달'), (PinStatus.later, '그 밖의 달')];

  @override
  Widget build(BuildContext context) {
    final today = store.today;
    final ready = store.status == LoadStatus.ready;
    final pins = festivalPins(store.festivals, today);
    final byStatus = countByStatus(pins);
    // 범례 숫자는 핀 수가 아니라 행사 수(전시 · 공연은 공연장 핀 하나에 여러 건이 묶여 있음)
    final byKind = countByKind(store.festivals, today);
    const small = TextStyle(fontSize: 12, fontWeight: FontWeight.w600);
    const count = TextStyle(fontSize: 12, color: AppColors.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(FestivalText.mapHeading, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        Text('${monthOf(today)}월 기준 · ${FestivalText.mapHint}', style: const TextStyle(fontSize: 14, color: AppColors.muted)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            for (final (status, label) in _legend)
              Row(mainAxisSize: MainAxisSize.min, children: [
                Container(width: 10, height: 10, decoration: BoxDecoration(color: pinColor(status), shape: BoxShape.circle)),
                const SizedBox(width: 6),
                Text(label, style: small),
                if (ready) Text(' ${byStatus[status]}', style: count),
              ]),
            _shapeLegend(round: true, label: '축제', count: ready ? byKind[FestivalKind.festival] : null),
            _shapeLegend(
              round: false,
              label: '팝업 · 전시 · 공연',
              count: ready
                  ? byKind[FestivalKind.popup]! + byKind[FestivalKind.exhibition]! + byKind[FestivalKind.performance]!
                  : null,
            ),
          ],
        ),
        const SizedBox(height: 12),
        // 서버에서 받기 전 · 실패하면 지도 대신 안내. 서버가 꺼져 있어도 홈 화면은 그대로 열립니다.
        switch (store.status) {
          LoadStatus.loading => const Padding(padding: EdgeInsets.all(32), child: LoadingView(message: FestivalText.loading)),
          LoadStatus.error => ErrorView(message: FestivalText.loadError, onRetry: store.load),
          LoadStatus.ready => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  child: SizedBox(
                    height: MediaQuery.sizeOf(context).width >= 768 ? 480 : 360,
                    child: FestivalMap(pins: pins, onPin: (pin) => _showPin(context, pin)),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(FestivalText.mapNotice, style: TextStyle(fontSize: 12, color: AppColors.muted)),
                // 경계 자료(CC BY 4.0) 출처 — 누르면 자료 저장소가 열립니다
                LinkText(
                  FestivalText.mapSource,
                  onTap: () => openLink(context, FestivalText.mapSourceUrl),
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                const SizedBox(height: 16),
                CultureHighlights(
                  festivals: store.festivals,
                  today: today,
                  onOpen: (f) => FestivalDetailScreen.open(context, f.id),
                  onKind: (kind) => shell.goFestivals(kind: kind),
                ),
              ],
            ),
        },
      ],
    );
  }

  Widget _shapeLegend({required bool round, required String label, required int? count}) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          color: AppColors.ink,
          shape: round ? BoxShape.circle : BoxShape.rectangle,
          borderRadius: round ? null : BorderRadius.circular(4),
        ),
        child: Icon(round ? Icons.set_meal : Icons.storefront, size: 10, color: Colors.white),
      ),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      if (count != null) Text(' $count', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
    ]);
  }

  /// 핀을 누르면 아래에서 올라오는 말풍선: 표시 · 이름 · 장소 · 기간 → 자세히 보기 / 목록에서 보기
  void _showPin(BuildContext context, FestivalPin pin) {
    final when = switch (pin.status) { PinStatus.now => ' · 이번 달 열려요', PinStatus.soon => ' · 다음 달 열려요', _ => '' };
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        // 말풍선이 내용 폭만큼 좁아지지 않게 화면 폭을 채웁니다.
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (pin.label != null)
                Text(pin.label!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.secondary)),
              Text(pin.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              Text(pin.place, style: const TextStyle(color: AppColors.muted)),
              Text('${pin.period}$when'),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final link in pin.links)
                  // 상세로 가는 것은 채운 버튼, 목록으로 가는 것은 테두리 버튼
                  if (link.festivalId != null)
                    FilledButton(
                      onPressed: () {
                        Navigator.pop(sheet);
                        FestivalDetailScreen.open(context, link.festivalId!);
                      },
                      child: Text(link.label),
                    )
                  else
                    OutlinedButton(
                      onPressed: () {
                        Navigator.pop(sheet);
                        shell.goFestivals(kind: link.kind);
                      },
                      child: Text(link.label),
                    ),
              ]),
            ],
          ),
        ),
      ),
    );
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
