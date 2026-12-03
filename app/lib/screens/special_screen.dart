import 'package:flutter/material.dart';

import '../brand.dart';
import '../theme.dart';
import '../widgets/state_views.dart';

/// 특별한 제주 탭: 늘 그 자리에 있는 제주다운 곳(오일장 · 오름 · 해수욕장 · 올레길 · 향토음식 · 신화와 박물관).
/// 웹 app/special/page.tsx 와 같은 구성입니다.
class SpecialScreen extends StatelessWidget {
  const SpecialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 바탕: 홈과 같은 그라데이션(위 귤빛 → 하늘 → 아래 연초록)
      body: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.skyGradient),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: const [
              CenteredBody(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(SpecialText.title, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
                    SizedBox(height: 4),
                    Text(SpecialText.hint, style: TextStyle(fontSize: 14, color: AppColors.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
