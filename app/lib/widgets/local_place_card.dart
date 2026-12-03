import 'package:flutter/material.dart';

import '../logic/local_places.dart';
import '../models/local_place.dart';
import '../theme.dart';
import 'favorite_button.dart';
import 'festival_icons.dart';

/// 특별한 제주 카드 한 장: 칸 색 아이콘 · 이름 · 주소 · 하트 → 한 줄(오일장은 장날 · 다음 장날) → 태그.
/// 칸마다 다른 것은 logic/local_places.dart 의 계산으로 받아 그리기만 합니다(웹 components/LocalPlaceCard.tsx).
class LocalPlaceCard extends StatelessWidget {
  const LocalPlaceCard({super.key, required this.place, required this.today, this.onOpen});
  final LocalPlace place;
  final String today;
  final VoidCallback? onOpen;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.local(place.section);
    final openToday = isOpenToday(place, today);
    return Card(
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: color,
                    child: Icon(festivalIcon(place.icon), size: 20, color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(place.name, style: const TextStyle(fontWeight: FontWeight.w700, height: 1.3)),
                        Text(
                          place.address.isEmpty ? place.region : place.address,
                          style: const TextStyle(fontSize: 12, color: AppColors.muted),
                        ),
                      ],
                    ),
                  ),
                  // 하트는 카드 누르기(상세)와 따로 눌립니다
                  FavoriteButton(id: place.id, color: color),
                ],
              ),
              const SizedBox(height: 8),
              // 오늘 서는 장은 칸 색 굵은 글씨로 눈에 띄게
              Text(
                placeLine(place, today),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: openToday ? FontWeight.w700 : FontWeight.w400,
                  color: openToday ? color : null,
                ),
              ),
              if (place.tags.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 6, children: [for (final tag in place.tags) TagPill(tag)]),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 작은 알약 태그(웹 rounded-pill bg-sky text-secondary)
class TagPill extends StatelessWidget {
  const TagPill(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: AppColors.sky, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.secondary),
      ),
    );
  }
}
