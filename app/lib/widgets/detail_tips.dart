import 'package:flutter/material.dart';

import '../brand.dart';
import '../controllers/detail_controller.dart';
import '../models/festival.dart';
import '../theme.dart';

/// 상세 화면의 꿀팁 두 상자: ① 공식 데이터로 정리한 꿀팁 ② AI 꿀팁(참고용, 후기 아님).
/// 두 상자의 생김새를 다르게 해서, 사실(데이터)과 AI 의 말을 헷갈리지 않게 합니다. (웹 components/DetailTips.tsx)
class DataTips extends StatelessWidget {
  const DataTips({super.key, required this.tips});
  final List<String> tips;

  @override
  Widget build(BuildContext context) {
    if (tips.isEmpty) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Heading(icon: Icons.lightbulb_outline, color: AppColors.primary, text: DetailText.tipsHeading),
            const SizedBox(height: 8),
            BulletList(tips),
            const SizedBox(height: 8),
            const Text(DetailText.tipsNote, style: TextStyle(fontSize: 12, color: AppColors.muted)),
          ],
        ),
      ),
    );
  }
}

class AiTipsBox extends StatelessWidget {
  const AiTipsBox({super.key, required this.ai, required this.status});
  final AiTips? ai;
  final AiStatus status;

  @override
  Widget build(BuildContext context) {
    final tips = status == AiStatus.ready ? (ai?.tips ?? const <String>[]) : const <String>[];
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const _Heading(icon: Icons.auto_awesome, color: AppColors.secondary, text: DetailText.aiHeading),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: const Text('AI 참고용',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.secondary)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (status == AiStatus.loading)
            const Text(DetailText.aiLoading, style: TextStyle(fontSize: 14, color: AppColors.muted))
          else if (tips.isEmpty)
            const Text(DetailText.aiUnavailable, style: TextStyle(fontSize: 14, color: AppColors.muted))
          else
            BulletList(tips),
          const SizedBox(height: 8),
          const Text(DetailText.aiNote, style: TextStyle(fontSize: 12, color: AppColors.muted)),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading({required this.icon, required this.color, required this.text});
  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 18, color: color),
      const SizedBox(width: 8),
      Text(text, style: const TextStyle(fontWeight: FontWeight.w700)),
    ]);
  }
}

/// 점 찍은 목록(웹의 <ul className="list-disc">)
class BulletList extends StatelessWidget {
  const BulletList(this.items, {super.key, this.style = const TextStyle(fontSize: 14)});
  final List<String> items;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('•  ', style: style),
              Expanded(child: Text(item, style: style)),
            ]),
          ),
      ],
    );
  }
}
