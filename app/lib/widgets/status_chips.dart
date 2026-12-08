import 'package:flutter/material.dart';

import '../brand.dart';
import '../models/festival.dart';
import '../theme.dart';

/// 문화생활 탭의 상태 칩(진행 중 · 곧 시작 · 지난, 웹 components/StatusChips.tsx).
/// 행사가 많은 달에도 지금 볼 수 있는 것부터 보이게 나눕니다. 고른 칩은 분야 색으로 칠해 위 분야 줄과 한 묶음으로 읽힙니다.
class StatusChips extends StatelessWidget {
  const StatusChips({super.key, required this.selected, required this.color, required this.counts, required this.onSelect});
  final FestivalStatus selected;

  /// 칩마다 개수(아직 모르면 null → 이름만)
  final Map<FestivalStatus, int>? counts;
  final Color color;
  final ValueChanged<FestivalStatus> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        for (final MapEntry(key: status, value: label) in CultureText.statuses.entries)
          Semantics(
            button: true,
            selected: status == selected,
            child: Material(
              color: status == selected ? color : AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                side: BorderSide(color: status == selected ? color : AppColors.line),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                onTap: () => onSelect(status),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  child: Text(
                    counts?[status] == null ? label : '$label ${counts![status]}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: status == selected ? Colors.white : AppColors.ink,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
