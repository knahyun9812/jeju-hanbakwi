import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../controllers/detail_controller.dart' show DetailStatus;
import '../controllers/local_detail_controller.dart';
import '../logic/festival_map.dart' show osmUrl;
import '../logic/local_places.dart';
import '../models/local_place.dart';
import '../models/review.dart';
import '../theme.dart';
import '../widgets/favorite_button.dart';
import '../widgets/local_place_card.dart' show TagPill;
import '../widgets/open_link.dart';
import '../widgets/review_section.dart';
import '../widgets/state_views.dart';

/// 특별한 제주 상세: 「← 오일장」 → 칸 색 띠(칸 · 지역) → 이름 · 하트 → 한 줄(오일장은 장날 · 다음 장날) · 태그
/// → 정보 표(장날 · 거리 · 높이 · 관람료 …, 서버가 칸마다 맞춰 줌) · 공식 안내 → 주소 · 지도에서 보기.
/// 강조색은 그 칸 색입니다. 웹 app/special/[id]/page.tsx 와 같은 순서. 자료는 [LocalDetailController] 가 받습니다.
class LocalDetailScreen extends StatefulWidget {
  const LocalDetailScreen({super.key, required this.id, this.toReviews = false});
  final String id;

  /// 나만의 리스트 「후기 쓰기」로 왔으면 후기 칸까지 내려 줍니다.
  final bool toReviews;

  /// 어디서든 특별한 제주 상세로 갈 때 이 함수 하나만 씁니다(카드 · 지도 핀 · 나만의 리스트 · 후기 쓰기).
  static Future<void> open(BuildContext context, String id, {bool toReviews = false}) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => LocalDetailScreen(id: id, toReviews: toReviews),
    ),
  );

  @override
  State<LocalDetailScreen> createState() => _LocalDetailScreenState();
}

class _LocalDetailScreenState extends State<LocalDetailScreen> {
  LocalDetailController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller ??= LocalDetailController(api: AppScope.of(context).api, id: widget.id)..load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  /// 「← 오일장」: 상세를 닫고 특별한 제주 탭을 그 칸으로 엽니다(칸을 모르면 지금 칸 그대로).
  void _back([LocalSection? section]) {
    AppScope.of(context).shell.goSpecial(section);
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
            DetailStatus.loading => const LoadingView(message: SpecialText.detailLoading),
            DetailStatus.error => ErrorView(message: SpecialText.loadError, onRetry: c.load),
            DetailStatus.notFound => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(SpecialText.notFound, style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  TextButton(onPressed: _back, child: Text(SpecialText.back(SpecialText.title))),
                ],
              ),
            ),
            DetailStatus.ready => _body(c.place!),
          },
        ),
      ),
    );
  }

  Widget _body(LocalPlace place) {
    final today = AppScope.of(context).local.today;
    final label = SpecialText.sections[place.section.name]!;
    final color = AppColors.local(place.section);
    final line = placeLine(place, today);
    final openToday = isOpenToday(place, today);
    const small = TextStyle(fontSize: 12, color: AppColors.muted);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        CenteredBody(
          maxWidth: 768,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => _back(place.section),
                  style: TextButton.styleFrom(foregroundColor: color, padding: EdgeInsets.zero),
                  child: Text(SpecialText.back(label), style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: 8),
              // 칸 색 띠: 어느 칸 · 어느 행정시인지
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppRadius.card)),
                child: Text(
                  '$label · ${place.region}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(place.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(width: 12),
                  FavoriteButton(id: place.id, color: color, withText: true),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                line,
                style: TextStyle(
                  fontWeight: openToday ? FontWeight.w700 : FontWeight.w400,
                  color: openToday ? color : AppColors.muted,
                ),
              ),
              // 오일장은 한 줄이 장날이라 소개 글을 따로 보여 줍니다(올레길처럼 한 줄에 이미 들어 있으면 생략)
              if (!line.contains(place.summary)) Text(place.summary, style: const TextStyle(color: AppColors.muted)),
              if (place.tags.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 6, children: [for (final tag in place.tags) TagPill(tag)]),
              ],
              if (place.info.isNotEmpty) ...[
                const SizedBox(height: 24),
                // 정보 표: 왼쪽 칸 색 줄 + 제목
                Container(
                  padding: const EdgeInsets.only(left: 8),
                  decoration: BoxDecoration(
                    border: Border(left: BorderSide(color: color, width: 4)),
                  ),
                  child: const Text(SpecialText.infoHeading, style: TextStyle(fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < place.info.length; i++) ...[
                        if (i > 0) const Divider(height: 1, color: AppColors.line),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 96,
                                child: Text(
                                  place.info[i].label,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.muted,
                                  ),
                                ),
                              ),
                              Expanded(child: Text(place.info[i].value, style: const TextStyle(fontSize: 14))),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Text(place.address.isEmpty ? place.region : place.address, style: const TextStyle(fontSize: 14)),
              Wrap(
                spacing: 12,
                children: [
                  LinkText(
                    SpecialText.mapLink,
                    onTap: () => openLink(context, osmUrl(place.lat, place.lng)),
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color),
                  ),
                  if (place.homepage != null)
                    LinkText(
                      SpecialText.homepage,
                      onTap: () => openLink(context, place.homepage!),
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text('${place.source} · ${SpecialText.notice}', style: small),
              const SizedBox(height: 32),
              ReviewSection(kind: ReviewKind.local, placeId: place.id, color: color, scrollHere: widget.toReviews),
            ],
          ),
        ),
      ],
    );
  }
}
