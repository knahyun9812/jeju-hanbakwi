import 'package:flutter/material.dart';

import '../brand.dart';
import '../logic/culture.dart';
import '../logic/festival_map.dart';
import '../logic/festivals.dart';
import '../models/festival.dart';
import '../theme.dart';
import 'festival_map.dart';
import 'local_map.dart' show showLocalPin;
import 'open_link.dart';

/// "제주 문화생활 지도": 제목 · 범례(색 = 분야, 크기 · 흐림 = 시기, 모양 = 축제/날짜가 정해진 것) → 지도 → 출처 안내.
/// 어떤 행사를 핀으로 올릴지는 부르는 쪽이 정합니다(첫 화면은 어디로 · 무엇을 · 언제로 거른 것, 나만의 리스트는 담은 것).
/// 제목 · 안내 문구도 부르는 쪽이 바꿀 수 있습니다(나만의 리스트는 「담은 곳 지도」).
/// 핀을 누르면 말풍선(상세 · 목록으로)이 올라옵니다. (웹 components/CultureMap.tsx)
class CultureMap extends StatelessWidget {
  const CultureMap({
    super.key,
    required this.festivals,
    required this.today,
    required this.onDetail,
    required this.onGenre,
    this.heading = FestivalText.mapHeading,
    this.hint = FestivalText.mapHint,
    this.extraPins = const [],
    this.onLocal,
  });
  final List<Festival> festivals;
  final String today;
  final ValueChanged<String> onDetail;
  final ValueChanged<FestivalGenre?> onGenre;
  final String heading;
  final String hint;

  /// 행사 말고 더 꽂을 핀(나만의 리스트에 담은 특별한 제주). 범례 개수에는 넣지 않습니다.
  final List<FestivalPin> extraPins;

  /// 특별한 제주 핀의 「자세히 보기」
  final ValueChanged<String>? onLocal;

  @override
  Widget build(BuildContext context) {
    final pins = [...festivalPins(festivals, today), ...extraPins];
    // 고른 조건에 행사가 있는 분야만 범례에 보입니다
    final byGenre = countByGenre(festivals, today);
    // 범례 숫자는 핀 수가 아니라 행사 수(전시 · 공연은 공연장 핀 하나에 여러 건이 묶여 있음)
    final shapes = countPinShapes(festivals, today);
    const small = TextStyle(fontSize: 12, fontWeight: FontWeight.w600);
    const count = TextStyle(fontSize: 12, color: AppColors.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(heading, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
        Text('${monthOf(today)}월 기준 · $hint', style: const TextStyle(fontSize: 14, color: AppColors.muted)),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            for (final g in genres)
              if (byGenre[g.genre]! > 0)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(color: AppColors.genre(g.genre), shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Text(g.label, style: small),
                    Text(' ${byGenre[g.genre]}', style: count),
                  ],
                ),
            _shapeLegend(round: true, label: '축제', count: shapes.yearly),
            _shapeLegend(round: false, label: '팝업 · 전시 · 공연', count: shapes.dated),
            const Text(FestivalText.mapSizeHint, style: count),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: SizedBox(
            height: MediaQuery.sizeOf(context).width >= 768 ? 480 : 360,
            child: FestivalMap(pins: pins, onPin: (pin) => _showPin(context, pin)),
          ),
        ),
        const SizedBox(height: 8),
        const Text(FestivalText.mapNotice, style: TextStyle(fontSize: 12, color: AppColors.muted)),
        // 경계 자료(CC BY 4.0) 출처 — 누르면 자료 저장소가 열립니다
        LinkText(
          FestivalText.mapSource,
          onTap: () => openLink(context, FestivalText.mapSourceUrl),
          style: const TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      ],
    );
  }

  Widget _shapeLegend({required bool round, required String label, required int? count}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: AppColors.ink,
            shape: round ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: round ? null : BorderRadius.circular(4),
          ),
          child: Icon(round ? Icons.set_meal : Icons.storefront, size: 10, color: Colors.white),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        if (count != null) Text(' $count', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
      ],
    );
  }

  /// 핀을 누르면 아래에서 올라오는 말풍선: 표시 · 이름 · 장소 · 기간 → 자세히 보기 / 목록에서 보기
  void _showPin(BuildContext context, FestivalPin pin) {
    // 특별한 제주 핀은 그쪽 말풍선(칸 색 · 장날 한 줄)
    if (pin.section != null) return showLocalPin(context, pin, onLocal);
    final when = switch (pin.status) {
      PinStatus.now => ' · 이번 달 열려요',
      PinStatus.soon => ' · 다음 달 열려요',
      _ => '',
    };
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        // 말풍선이 내용 폭만큼 좁아지지 않게 화면 폭을 채웁니다.
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (pin.label != null)
                Text(
                  pin.label!,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.secondary),
                ),
              Text(pin.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              Text(pin.place, style: const TextStyle(color: AppColors.muted)),
              Text('${pin.period}$when'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final link in pin.links)
                    // 상세로 가는 것은 채운 버튼, 목록으로 가는 것은 테두리 버튼
                    if (link.festivalId != null)
                      FilledButton(
                        onPressed: () {
                          Navigator.pop(sheet);
                          onDetail(link.festivalId!);
                        },
                        child: Text(link.label),
                      )
                    else
                      OutlinedButton(
                        onPressed: () {
                          Navigator.pop(sheet);
                          onGenre(link.genre);
                        },
                        child: Text(link.label),
                      ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
