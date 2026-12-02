import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';

/// 하트 버튼: 누르면 나만의 리스트에 담기 / 빼기. 카드 · 상세에서 씁니다(웹 components/FavoriteButton.tsx).
/// 색은 그 분야 색(전시·예술이면 보라), [withText] 면 "나만의 리스트에 담기 / 담았어요" 글자도 붙입니다.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.id, required this.color, this.withText = false});
  final String id;
  final Color color;
  final bool withText;

  @override
  Widget build(BuildContext context) {
    final favorites = AppScope.of(context).favorites;
    return ListenableBuilder(
      listenable: favorites,
      builder: (context, _) {
        final saved = favorites.has(id);
        final icon = Icon(saved ? Icons.favorite : Icons.favorite_border, color: color);
        final tip = saved ? MyListText.remove : MyListText.add;
        if (!withText) {
          return IconButton(tooltip: tip, onPressed: () => favorites.toggle(id), icon: icon);
        }
        return Semantics(
          label: tip,
          child: OutlinedButton.icon(
            onPressed: () => favorites.toggle(id),
            icon: icon,
            label: Text(saved ? MyListText.saved : MyListText.add, style: TextStyle(color: color)),
            style: OutlinedButton.styleFrom(side: BorderSide(color: color)),
          ),
        );
      },
    );
  }
}
