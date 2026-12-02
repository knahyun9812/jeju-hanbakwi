import 'package:flutter/material.dart';

import '../logic/festivals.dart';
import '../models/festival.dart';
import '../theme.dart';
import 'festival_icons.dart';

/// 문화생활 표지 아래 "목차": 01 전시·예술 ~ 09 팝업. 잡지 목차처럼 번호 · 이름 · 작은 설명 · 개수 · 아이콘을 줄 세웁니다.
/// 누르면 아래 목록이 그 분야로 걸러지고, 한 번 더 누르면 "전체"로 돌아갑니다. 웹 components/GenreIndex.tsx 와 같습니다.
class GenreIndex extends StatelessWidget {
  const GenreIndex({super.key, required this.counts, required this.selected, required this.onSelect});

  /// 칸마다 개수(서버에서 받기 전이면 null → 숫자 없이)
  final Map<FestivalGenre, int>? counts;

  /// 지금 고른 칸 이름("전시·예술" …, 분야가 아니면 다른 글)
  final String selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.ink))),
      child: Column(
        children: [
          for (final (i, g) in genres.indexed) _row(i + 1, g.genre, g.label, g.hint),
        ],
      ),
    );
  }

  Widget _row(int number, FestivalGenre genre, String label, String hint) {
    final active = selected == label;
    final count = counts?[genre];
    final fg = active ? Colors.white : AppColors.ink;
    final sub = active ? Colors.white70 : AppColors.muted;
    return Semantics(
      button: true,
      selected: active,
      child: Material(
        color: active ? AppColors.ink : Colors.transparent,
        child: InkWell(
          onTap: () => onSelect(active ? '전체' : label),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.line))),
            child: Row(children: [
              SizedBox(
                width: 28,
                child: Text(number.toString().padLeft(2, '0'),
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: sub)),
              ),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: fg)),
                  Text(hint, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: sub)),
                ]),
              ),
              if (count != null)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Text('$count',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: active ? Colors.white : (count == 0 ? AppColors.line : AppColors.ink))),
                ),
              Icon(genreIcon(genre), size: 20, color: active ? Colors.white : AppColors.secondary),
            ]),
          ),
        ),
      ),
    );
  }
}
