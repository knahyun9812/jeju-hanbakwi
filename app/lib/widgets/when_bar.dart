import 'package:flutter/material.dart';

import '../brand.dart';
import '../logic/when.dart';
import '../models/weather.dart';
import '../logic/weather_rules.dart';
import '../theme.dart';

/// "언제 갈까요" 줄: 언제든 · 오늘 · 이번 주말 · 날짜 고르기 + 실내만 보기. (웹 components/WhenBar.tsx)
class WhenBar extends StatelessWidget {
  const WhenBar({
    super.key,
    required this.when,
    required this.indoorOnly,
    required this.today,
    required this.onWhen,
    required this.onIndoorOnly,
  });

  final When when;
  final bool indoorOnly;
  final String today; // 날짜 고르기의 가장 이른 날
  final ValueChanged<When> onWhen;
  final ValueChanged<bool> onIndoorOnly;

  @override
  Widget build(BuildContext context) {
    final picked = (when != null && when != 'today' && when != 'weekend') ? when : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(children: [
          Icon(Icons.calendar_month_outlined, size: 14),
          SizedBox(width: 4),
          Text(WhenText.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _chip(WhenText.any, when == null, () => onWhen(null)),
              _chip(WhenText.today, when == 'today', () => onWhen('today')),
              _chip(WhenText.weekend, when == 'weekend', () => onWhen('weekend')),
              _chip(picked == null ? WhenText.pickDate : shortDay(picked), picked != null, () => _pickDate(context, picked),
                  icon: Icons.event),
              _chip(WhenText.indoorOnly, indoorOnly, () => onIndoorOnly(!indoorOnly), icon: Icons.umbrella),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _pickDate(BuildContext context, String? picked) async {
    DateTime parse(String day) => DateTime(int.parse(day.substring(0, 4)), int.parse(day.substring(5, 7)), int.parse(day.substring(8, 10)));
    final first = parse(today);
    final date = await showDatePicker(
      context: context,
      initialDate: picked == null ? first : parse(picked),
      firstDate: first,
      lastDate: first.add(const Duration(days: 365)),
      helpText: WhenText.pickDate,
    );
    if (date != null) onWhen(dayText(date));
  }

  Widget _chip(String label, bool on, VoidCallback onTap, {IconData? icon}) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: on,
        onSelected: (_) => onTap(),
        avatar: icon == null ? null : Icon(icon, size: 16, color: on ? Colors.white : AppColors.ink),
        label: Text(label),
        // 웹처럼 고른 칩은 진한 남색(ink) 바탕
        selectedColor: AppColors.ink,
        labelStyle: TextStyle(
          fontFamily: 'Pretendard',
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: on ? Colors.white : AppColors.ink,
        ),
      ),
    );
  }
}

/// 고른 날(언제든이면 오늘)에 비 소식이 있으면 "실내만 보기"를 권하는 띠.
/// 날씨를 못 받았거나 맑으면 아무것도 그리지 않습니다. (웹 components/RainNotice.tsx)
class RainNotice extends StatelessWidget {
  const RainNotice({super.key, required this.weather, required this.days, required this.indoorOnly, required this.onIndoorOnly});
  final Weather? weather;
  final List<String> days;
  final bool indoorOnly;
  final ValueChanged<bool> onIndoorOnly;

  @override
  Widget build(BuildContext context) {
    final w = weather;
    final rain = w == null ? null : rainOn(w, days);
    if (rain == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.1),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Icon(Icons.umbrella, color: AppColors.secondary),
          Text(WhenText.rain(shortDay(rain.date), rain.area, rain.rainProb), style: const TextStyle(fontSize: 14)),
          if (!indoorOnly)
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.secondary),
              onPressed: () => onIndoorOnly(true),
              child: const Text(WhenText.rainButton),
            ),
        ],
      ),
    );
  }
}
