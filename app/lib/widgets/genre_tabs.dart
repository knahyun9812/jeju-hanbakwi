import 'package:flutter/material.dart';

import '../logic/festivals.dart';
import '../models/festival.dart';
import '../theme.dart';

/// 문화생활 탭 위쪽 분야 아홉 개 가로 줄(웹 components/GenreTabs.tsx). 고른 분야는 그 분야 색으로 칠합니다.
class GenreTabs extends StatelessWidget {
  const GenreTabs({super.key, required this.selected, required this.counts, required this.onSelect});
  final FestivalGenre selected;

  /// 분야마다 개수(아직 모르면 null → 숫자 없이)
  final Map<FestivalGenre, int>? counts;
  final ValueChanged<FestivalGenre> onSelect;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final g in genres) ...[if (g != genres.first) const SizedBox(width: 6), _chip(g.genre, g.label)],
        ],
      ),
    );
  }

  Widget _chip(FestivalGenre genre, String label) {
    final active = genre == selected;
    final color = AppColors.genre(genre);
    final count = counts?[genre];
    return Semantics(
      button: true,
      selected: active,
      child: Material(
        color: active ? color : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          side: BorderSide(color: active ? color : AppColors.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          onTap: () => onSelect(genre),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            child: Text(
              count == null ? label : '$label $count',
              style: TextStyle(fontWeight: FontWeight.w700, color: active ? Colors.white : color),
            ),
          ),
        ),
      ),
    );
  }
}
