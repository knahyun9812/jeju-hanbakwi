import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../controllers/detail_controller.dart';
import '../logic/festival_map.dart';
import '../logic/festivals.dart';
import '../models/festival.dart';
import '../models/review.dart';
import '../theme.dart';
import '../widgets/detail_tips.dart';
import '../widgets/favorite_button.dart';
import '../widgets/festival_photo.dart';
import '../widgets/open_link.dart';
import '../widgets/review_section.dart';
import '../widgets/state_views.dart';

/// 문화생활 상세: 사진 · 이름 · 기간 → 공식 정보 표 → 데이터 꿀팁 → AI 꿀팁(참고용) → 장소 안내.
/// 웹 app/festivals/[id]/page.tsx 와 같은 순서입니다. 자료는 [DetailController] 가 서버에서 받고, 이 파일은 그리기만 합니다.
class FestivalDetailScreen extends StatefulWidget {
  const FestivalDetailScreen({super.key, required this.id, this.toReviews = false});
  final String id;

  /// 나만의 리스트 「후기 쓰기」로 왔으면 후기 칸까지 내려 줍니다.
  final bool toReviews;

  /// 어디서든 상세로 갈 때 이 함수 하나만 씁니다(카드 · 지도 핀 · 후기 쓰기).
  static Future<void> open(BuildContext context, String id, {bool toReviews = false}) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => FestivalDetailScreen(id: id, toReviews: toReviews),
    ),
  );

  @override
  State<FestivalDetailScreen> createState() => _FestivalDetailScreenState();
}

class _FestivalDetailScreenState extends State<FestivalDetailScreen> {
  DetailController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller ??= DetailController(api: AppScope.of(context).api, id: widget.id)..load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  /// "← 전시·예술 카드": 상세를 닫고 문화생활 탭을 그 분야 카드로 엽니다(분야가 없으면 홈 탭으로).
  void _back(FestivalGenre? genre) {
    final shell = AppScope.of(context).shell;
    genre == null ? shell.goTab(ShellController.homeTab) : shell.goCulture(genre);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller!;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: c,
          builder: (context, _) => switch (c.status) {
            DetailStatus.loading => const LoadingView(message: DetailText.loading),
            DetailStatus.error => ErrorView(message: FestivalText.loadError, onRetry: c.load),
            DetailStatus.notFound => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(DetailText.notFound, style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  TextButton(onPressed: () => _back(null), child: const Text(DetailText.back)),
                ],
              ),
            ),
            DetailStatus.ready => _body(c),
          },
        ),
      ),
    );
  }

  Widget _body(DetailController c) {
    final detail = c.detail!;
    final f = detail.festival;
    final label = genreLabel(f.genre);
    // 분야 색: 띠 · 돌아가기 · 하트 · 공식 안내 버튼을 이 색으로(전시·예술이면 보라)
    final color = AppColors.genre(f.genre);
    final venue = detail.venue;
    const section = TextStyle(fontWeight: FontWeight.w700);
    const muted = TextStyle(fontSize: 14, color: AppColors.muted);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        CenteredBody(
          maxWidth: 760,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinkText(
                '← $label ${DetailText.backToDeck}',
                onTap: () => _back(f.genre),
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color),
              ),
              const SizedBox(height: 12),
              FestivalPhoto(festival: f),
              if (f.image != null) PhotoCredit(festival: f),
              const SizedBox(height: 8),
              // 분야 띠: 넘겨 보던 카드와 같은 색
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppRadius.pill)),
                child: Text(
                  '$label · ${periodLabel(f)}',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ),
              const SizedBox(height: 8),
              Text(f.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('${f.region} · ${f.place}', style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: FavoriteButton(id: f.id, color: color, withText: true),
              ),
              const SizedBox(height: 24),

              // 공식 정보 표
              Text(DetailText.infoHeading, style: section.copyWith(color: color)),
              const SizedBox(height: 12),
              Card(
                child: Column(
                  children: [
                    for (var i = 0; i < detail.info.length; i++) ...[
                      if (i > 0) const Divider(height: 1, color: AppColors.line),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 80,
                              child: Text(
                                detail.info[i].label,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.muted,
                                ),
                              ),
                            ),
                            Expanded(child: Text(detail.info[i].value, style: const TextStyle(fontSize: 14))),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (f.homepage != null) ...[
                const SizedBox(height: 12),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: color),
                  onPressed: () => openLink(context, f.homepage!),
                  child: const Text(DetailText.officialLink),
                ),
              ],
              const SizedBox(height: 24),
              DataTips(tips: detail.tips),
              if (detail.tips.isNotEmpty) const SizedBox(height: 24),
              AiTipsBox(ai: c.ai, status: c.aiStatus),
              const SizedBox(height: 24),

              // 장소 안내(공식 누리집에서 확인한 것만, 없으면 장소 이름)
              Text(DetailText.venueHeading, style: section.copyWith(color: color)),
              const SizedBox(height: 8),
              if (venue == null)
                Text(f.place, style: muted)
              else ...[
                Text(
                  '${venue.name} · ${venue.address}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                BulletList(venue.notes, style: muted),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text('${DetailText.venueNote} ', style: TextStyle(fontSize: 12, color: AppColors.muted)),
                    if (venue.page.isNotEmpty)
                      LinkText(
                        DetailText.venueLink,
                        onTap: () => openLink(context, venue.page),
                        style: const TextStyle(fontSize: 12, color: AppColors.muted),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 4),
              LinkText(
                DetailText.mapLink,
                onTap: () => openLink(context, osmUrl(f.lat, f.lng)),
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color),
              ),
              const SizedBox(height: 32),
              ReviewSection(kind: ReviewKind.festival, placeId: f.id, color: color, scrollHere: widget.toReviews),
            ],
          ),
        ),
      ],
    );
  }
}
