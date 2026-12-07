import 'package:flutter/material.dart';

/// 귤 아이콘: Material Icons 에 귤 그림이 없어 동그라미 테두리 + 꼭지 잎으로 그립니다(웹 lucide Citrus 자리).
/// 색 · 크기를 안 주면 둘레의 IconTheme(아래 탭 바의 고른 색 등)을 따릅니다.
class TangerineIcon extends StatelessWidget {
  const TangerineIcon({super.key, this.size, this.color});
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    final c = color ?? theme.color;
    return SizedBox(
      width: s,
      height: s,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Icon(Icons.circle_outlined, size: s * 0.86, color: c),
          ),
          Positioned(
            top: -s * 0.08,
            right: s * 0.1,
            child: Icon(Icons.eco, size: s * 0.45, color: c),
          ),
        ],
      ),
    );
  }
}
