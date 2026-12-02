import 'package:flutter/material.dart';

import '../logic/festivals.dart';
import '../theme.dart';

/// 문화생활 분류 줄(가로로 밀기): 「전체」와 축제의 성격(꽃 · 바다 · 먹거리 · 특산품). 고른 칸은 아래 밑줄.
/// 분야 아홉 칸(전시·예술 …)은 분야 아홉 칸 버튼(widgets/genre_grid.dart)이 맡아서 여기서는 뺍니다.
/// 웹 components/FestivalCategoryBar.tsx · IconCategoryBar.tsx 와 같은 모양입니다.
class CategoryBar extends StatelessWidget {
  const CategoryBar({super.key, required this.selected, required this.onSelect});
  final String selected;
  final ValueChanged<String> onSelect;

  // 분류 이름 → 아이콘. 태그 칸을 더하면 여기에도 한 줄 더합니다.
  static IconData _icon(FestivalCategory c) => switch (c.label) {
        '꽃 축제' => Icons.local_florist_outlined,
        '바다' => Icons.waves,
        '먹거리' => Icons.restaurant,
        '특산품' => Icons.card_giftcard,
        _ => Icons.grid_view,
      };

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final c in festivalCategories.where((c) => c.genre == null))
              Semantics(
                button: true,
                selected: c.label == selected,
                child: InkWell(
                  onTap: () => onSelect(c.label),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 10),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: c.label == selected ? AppColors.ink : Colors.transparent, width: 2),
                      ),
                    ),
                    child: Column(
                      children: [
                        Icon(_icon(c), size: 24, color: c.label == selected ? AppColors.ink : AppColors.muted),
                        const SizedBox(height: 6),
                        Text(
                          c.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: c.label == selected ? AppColors.ink : AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
