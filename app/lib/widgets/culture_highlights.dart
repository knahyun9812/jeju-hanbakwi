import 'package:flutter/material.dart';

import '../brand.dart';
import '../logic/culture.dart';
import '../logic/festivals.dart';
import '../models/festival.dart';
import '../theme.dart';
import 'festival_icons.dart';
import 'genre_grid.dart';

/// 홈 지도 바로 아래 "분야별로 보기": 전시·예술 ~ 팝업 아홉 버튼(3 × 3) → 고른 분야에서 지금 열린 · 곧 열릴 것 6개
/// → "전시·예술 23곳 전체 보기"(문화생활 탭을 그 분야로). 웹 components/CultureHighlights.tsx 와 같습니다.
/// 행사가 아직 없는 칸(문화공간 등)도 버튼은 두고 안내 문구를 보여 주며, "0곳 전체 보기"는 숨깁니다.
/// 고른 버튼은 이 상자 안에서만 쓰는 화면 상태라 여기서 들고 있습니다. 계산은 logic/culture.dart 에 있습니다.
class CultureHighlights extends StatefulWidget {
  const CultureHighlights({super.key, required this.festivals, required this.today, required this.onOpen, required this.onGenre});
  final List<Festival> festivals;
  final String today;
  final ValueChanged<Festival> onOpen;
  final ValueChanged<FestivalGenre> onGenre;

  @override
  State<CultureHighlights> createState() => _CultureHighlightsState();
}

class _CultureHighlightsState extends State<CultureHighlights> {
  static const _showCount = 6;
  FestivalGenre _genre = FestivalGenre.art;

  @override
  Widget build(BuildContext context) {
    final counts = countByGenre(widget.festivals, widget.today);
    final items = upcomingByGenre(widget.festivals, _genre, widget.today).take(_showCount).toList();
    final label = genreLabel(_genre);
    final none = counts[_genre] == 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(FestivalText.kindHeading, style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        // 아홉 버튼(3 × 3, widgets/genre_grid.dart). 누르면 아래 목록이 그 분야로 바뀝니다.
        GenreGrid(counts: counts, selected: _genre, onSelect: (g) => setState(() => _genre = g)),
        const SizedBox(height: 12),
        if (items.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(none ? FestivalText.genreNone(label) : FestivalText.kindEmpty(label),
                  style: const TextStyle(fontSize: 14, color: AppColors.muted)),
            ),
          )
        else
          for (final item in items)
            Padding(padding: const EdgeInsets.only(bottom: 12), child: _itemCard(item)),
        if (!none)
          TextButton(
            onPressed: () => widget.onGenre(_genre),
            child: Text('$label ${counts[_genre]}곳 전체 보기',
                style: const TextStyle(color: AppColors.secondary, decoration: TextDecoration.underline)),
          ),
      ],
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
