import 'package:flutter/material.dart';

import '../logic/festivals.dart';
import '../models/festival.dart';
import '../theme.dart';
import 'festival_icons.dart';

/// 분야 아홉 칸 버튼(3 × 3): 전시·예술 ~ 팝업. 아이콘 · 이름 · 개수를 보여 주고, 누르면 그 분야를 고릅니다.
/// 첫 화면 "분야별로 보기"에 씁니다. 고른 값은 받은 그대로 그리고, 바뀌면 알려 주기만 합니다.
/// (웹 components/GenreGrid.tsx)
class GenreGrid extends StatelessWidget {
  const GenreGrid({super.key, required this.counts, required this.selected, required this.onSelect});

  /// 칸마다 개수(아직 모르면 null → 숫자 없이)
  final Map<FestivalGenre, int>? counts;

  /// 지금 고른 분야(없으면 null)
  final FestivalGenre? selected;
  final ValueChanged<FestivalGenre> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var row = 0; row < genres.length; row += 3) ...[
          if (row > 0) const SizedBox(height: 6),
          Row(
            children: [
              for (final g in genres.skip(row).take(3)) ...[
                if (g != genres[row]) const SizedBox(width: 6),
                Expanded(child: _button(g.genre, g.label)),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _button(FestivalGenre genre, String label) {
    final active = genre == selected;
    final fg = active ? Colors.white : AppColors.ink;
    final count = counts?[genre];
    return Semantics(
      button: true,
      selected: active,
      // 칸 색 = 그 분야의 지도 핀 색(AppColors.genre). 고르면 칸 전체가 그 색으로 칠해집니다.
      child: Material(
        color: active ? AppColors.genre(genre) : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(color: active ? AppColors.genre(genre) : AppColors.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.card),
          onTap: () => onSelect(genre),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              children: [
                Icon(genreIcon(genre), size: 22, color: active ? Colors.white : AppColors.genre(genre)),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: fg),
                ),
                if (count != null)
                  Text(
                    '$count',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: active ? Colors.white70 : (count == 0 ? AppColors.line : AppColors.muted),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
