// 홈 지도 위 "내 위치" 부품: 오른쪽 위 버튼 두 개 · 왼쪽 아래 안내 한 줄 · 파란 점 (웹 components/MyLocationLayer.tsx)
import 'package:flutter/material.dart';

import '../brand.dart';
import '../theme.dart';

/// 오른쪽 위 「내 위치」 · 「제주 전체」
class MyLocationButtons extends StatelessWidget {
  const MyLocationButtons({super.key, required this.onMe, required this.onAll});
  final VoidCallback onMe;
  final VoidCallback onAll;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      _MapButton(label: LocationText.meButton, onTap: onMe),
      const SizedBox(width: 6),
      _MapButton(label: LocationText.allButton, onTap: onAll),
    ]);
  }
}

class _MapButton extends StatelessWidget {
  const _MapButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const StadiumBorder(side: BorderSide(color: AppColors.line)),
      elevation: 1,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.ink)),
        ),
      ),
    );
  }
}

/// 왼쪽 아래: 왜 이 화면인지 한 줄("내 위치 주변을 보여 드려요", "제주 밖에 계셔서 …")
class MapMessage extends StatelessWidget {
  const MapMessage(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.ink)),
    );
  }
}

/// 지도 위 "내 위치" 파란 점(웹 globals.css 의 .map-me). 둘레의 옅은 원은 "대략 이쯤"이라는 뜻
class MyLocationDot extends StatelessWidget {
  const MyLocationDot({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: LocationText.meButton,
      child: Center(
        child: Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: AppColors.mapMe,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: [
              BoxShadow(color: AppColors.mapMe.withValues(alpha: 0.25), spreadRadius: 7),
              const BoxShadow(color: Color(0x4D000000), blurRadius: 4, offset: Offset(0, 1)),
            ],
          ),
        ),
      ),
    );
  }
}
