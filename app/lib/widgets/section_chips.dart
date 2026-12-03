import 'package:flutter/material.dart';

import '../brand.dart';
import '../models/local_place.dart';
import '../theme.dart';

/// 특별한 제주 맨 위 여섯 칸 고르개(옆으로 밀기). 고른 칸은 칩 전체가 그 칸 색(웹 components/SectionChips.tsx).
/// [counts] 가 null 이면(불러오는 중 · 오류) 숫자를 빼고 그립니다.
class SectionChips extends StatelessWidget {
  const SectionChips({super.key, required this.selected, required this.counts, required this.onSelect});
  final LocalSection selected;
  final Map<LocalSection, int>? counts;
  final ValueChanged<LocalSection> onSelect;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final s in LocalSection.values) Padding(padding: const EdgeInsets.only(right: 8), child: _chip(s)),
        ],
      ),
    );
  }

  Widget _chip(LocalSection s) {
    final active = s == selected;
    final color = AppColors.local(s);
    return ChoiceChip(
      selected: active,
      onSelected: (_) => onSelect(s),
      selectedColor: color,
      side: BorderSide(color: active ? color : AppColors.line),
      // 고르지 않은 칩은 앞에 칸 색 점을 찍어 어느 색이 어느 칸인지 알려 줍니다.
      avatar: active ? null : CircleAvatar(radius: 5, backgroundColor: color),
      label: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: SpecialText.sections[s.name]!),
            if (counts != null)
              TextSpan(
                text: ' ${counts![s]}',
                style: TextStyle(color: active ? Colors.white70 : AppColors.muted),
              ),
          ],
        ),
        style: TextStyle(
          fontFamily: 'Pretendard',
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: active ? Colors.white : AppColors.ink,
        ),
      ),
    );
  }
}
