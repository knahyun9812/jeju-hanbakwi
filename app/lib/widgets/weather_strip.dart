import 'package:flutter/material.dart';

import '../brand.dart';
import '../logic/weather_rules.dart';
import '../models/weather.dart';
import '../theme.dart';
import 'open_link.dart';

/// 홈 첫머리의 날씨 띠: "제주시 맑음 8° ~ 12°" + 이번 주말 문화생활 보기. 오늘 비 소식이면 실내 행사로 안내합니다.
/// 날씨를 못 받으면(서버 · 날씨 서비스 오류) 이번 주말 링크만 보여 줍니다. (웹 components/WeatherStrip.tsx)
class WeatherStrip extends StatelessWidget {
  const WeatherStrip({super.key, required this.weather, required this.today, required this.onRainy, required this.onWeekend});
  final Weather? weather;
  final String today;
  final VoidCallback onRainy; // 오늘 열린 실내 행사 보기
  final VoidCallback onWeekend; // 이번 주말 문화생활 보기

  @override
  Widget build(BuildContext context) {
    final w = weather;
    final summary = w == null ? null : todaySummary(w, today);
    final rainy = w?.rainyToday ?? false;
    const link = TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.secondary);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: rainy ? AppColors.secondary.withValues(alpha: 0.1) : AppColors.surface,
        border: Border.all(color: rainy ? AppColors.secondary.withValues(alpha: 0.4) : AppColors.line),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (summary != null)
            Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(rainy ? Icons.umbrella : Icons.wb_sunny_outlined, size: 18, color: rainy ? AppColors.secondary : AppColors.primary),
              const SizedBox(width: 8),
              Text(summary, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
            ]),
          if (rainy) const Text(WhenText.homeRain, style: TextStyle(fontSize: 14, color: AppColors.muted)),
          if (rainy) LinkText(WhenText.homeRainLink, onTap: onRainy, style: link),
          LinkText(WhenText.homeWeekendLink, onTap: onWeekend, style: link),
        ],
      ),
    );
  }
}
