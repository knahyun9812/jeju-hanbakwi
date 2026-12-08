import 'package:flutter/material.dart';

import '../models/festival.dart';
import '../theme.dart';
import 'favorite_button.dart';
import 'festival_photo.dart';

/// 문화생활 탭의 작은 카드: 사진 + 행사 이름 + 하트만(웹 components/MiniCard.tsx).
/// 날짜 · 장소 · 전화 같은 자세한 것은 상세 화면에서 봅니다. 한 장에 위아래 두 개씩 놓여 더 많이 훑어볼 수 있습니다.
class MiniCard extends StatelessWidget {
  const MiniCard({super.key, required this.festival, required this.onOpen});
  final Festival festival;
  final VoidCallback onOpen;

  /// 사진 아래 이름 줄(두 줄) · 여백 높이. 카드 묶음이 한 장 높이를 셀 때 씁니다.
  static const titleHeight = 72.0;

  @override
  Widget build(BuildContext context) {
    final color = AppColors.genre(festival.genre);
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
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: FestivalPhoto(festival: festival, wide: true),
            ),
            SizedBox(
              height: titleHeight - 8,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 0, 0),
                      child: Text(
                        festival.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, height: 1.3),
                      ),
                    ),
                  ),
                  FavoriteButton(id: festival.id, color: color),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
