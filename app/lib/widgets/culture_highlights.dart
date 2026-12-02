import 'package:flutter/material.dart';

import '../brand.dart';
import '../logic/culture.dart';
import '../logic/festivals.dart';
import '../models/festival.dart';
import '../theme.dart';
import 'festival_icons.dart';

/// 홈 지도 바로 아래 "분야별로 보기": 전시 · 팝업 · 축제 · 공연 · 스포츠 다섯 버튼 → 고른 분야에서 지금 열린 · 곧 열릴 것 6개
/// → "전시 23곳 전체 보기"(문화생활 탭을 그 분야로). 웹 components/CultureHighlights.tsx 와 같습니다.
/// 고른 버튼은 이 상자 안에서만 쓰는 화면 상태라 여기서 들고 있습니다. 계산은 logic/culture.dart 에 있습니다.
class CultureHighlights extends StatefulWidget {
  const CultureHighlights({super.key, required this.festivals, required this.today, required this.onOpen, required this.onKind});
  final List<Festival> festivals;
  final String today;
  final ValueChanged<Festival> onOpen;
  final ValueChanged<FestivalKind> onKind;

  @override
  State<CultureHighlights> createState() => _CultureHighlightsState();
}

class _CultureHighlightsState extends State<CultureHighlights> {
  static const _showCount = 6;
  FestivalKind _kind = FestivalKind.exhibition;

  @override
  Widget build(BuildContext context) {
    final counts = countByKind(widget.festivals, widget.today);
    final items = upcomingByKind(widget.festivals, _kind, widget.today).take(_showCount).toList();
    final label = kindLabel(_kind);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(FestivalText.kindHeading, style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        // 다섯 버튼. 누르면 아래 목록이 그 분야로 바뀝니다.
        Row(
          children: [
            for (final kind in kindLabels.keys) ...[
              if (kind != kindLabels.keys.first) const SizedBox(width: 6),
              Expanded(child: _kindButton(kind, counts[kind] ?? 0)),
            ],
          ],
        ),
        const SizedBox(height: 12),
        if (items.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(FestivalText.kindEmpty(label), style: const TextStyle(fontSize: 14, color: AppColors.muted)),
            ),
          )
        else
          for (final item in items)
            Padding(padding: const EdgeInsets.only(bottom: 12), child: _itemCard(item)),
        TextButton(
          onPressed: () => widget.onKind(_kind),
          child: Text('$label ${counts[_kind]}곳 전체 보기',
              style: const TextStyle(color: AppColors.secondary, decoration: TextDecoration.underline)),
        ),
      ],
    );
  }

  Widget _kindButton(FestivalKind kind, int count) {
    final active = kind == _kind;
    final fg = active ? Colors.white : AppColors.ink;
    return Semantics(
      button: true,
      selected: active,
      child: Material(
        color: active ? AppColors.ink : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: active ? AppColors.ink : AppColors.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.card),
          onTap: () => setState(() => _kind = kind),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(children: [
              Icon(kindIcon(kind), size: 22, color: fg),
              const SizedBox(height: 4),
              Text(kindLabel(kind), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: fg)),
              Text('$count',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: active ? Colors.white70 : AppColors.muted)),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _itemCard(Festival item) {
    final open = isOpenToday(item, widget.today); // 열린 곳은 감귤색, 곧 열릴 곳은 바다색
    final tone = open ? AppColors.primary : AppColors.secondary;
    return Card(
      child: InkWell(
        onTap: () => widget.onOpen(item),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 포스터가 있으면 작은 포스터, 없으면 분야 그림
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: item.image != null
                    ? SizedBox(
                        width: 48,
                        height: 64,
                        child: Image.network(
                          item.image!.src,
                          fit: BoxFit.cover,
                          webHtmlElementStrategy: WebHtmlElementStrategy.fallback, // 이유는 festival_photo.dart
                          errorBuilder: (_, _, _) => _iconBox(item, tone),
                        ),
                      )
                    : _iconBox(item, tone),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(cultureStatusText(item, widget.today),
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: tone)),
                    Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text('${item.region} · ${item.place}',
                        maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                    if (item.highlights.isNotEmpty)
                      Text(item.highlights.join(' · '),
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _iconBox(Festival item, Color tone) => Container(
        width: 36,
        height: 36,
        color: tone,
        child: Icon(festivalIcon(item.icon), size: 18, color: Colors.white),
      );
}
