import 'package:flutter/material.dart';

import '../brand.dart';
import '../logic/festivals.dart';
import '../models/festival.dart';
import '../theme.dart';
import 'favorite_button.dart';
import 'festival_photo.dart';

/// 문화생활 탭 · 나만의 리스트의 큰 카드: 분야 색 테두리 · 띠 → 사진 → 이름 + 하트 → 장소 → 기간 → 소개 → 자세히 보기.
/// 웹 components/DeckCard.tsx 와 같은 순서입니다. 카드를 누르면 [onOpen](상세 화면).
class DeckCard extends StatelessWidget {
  const DeckCard({super.key, required this.festival, required this.onOpen});
  final Festival festival;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final f = festival;
    final color = AppColors.genre(f.genre);
    return Material(
      color: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: color, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 분야 띠: 카드를 넘길 때 어느 분야인지 색으로 바로 보이게
            Container(
              color: color,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                genreLabel(f.genre),
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: FestivalPhoto(festival: f),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 4, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          f.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                      ),
                      FavoriteButton(id: f.id, color: color),
                    ],
                  ),
                  Text('${f.region} · ${f.place}', style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                  const SizedBox(height: 2),
                  Text(
                    periodLabel(f),
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color),
                  ),
                  if (f.summary.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(f.summary, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14)),
                  ],
                  const SizedBox(height: 10),
                  Text(
                    '${CultureText.detail} →',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
