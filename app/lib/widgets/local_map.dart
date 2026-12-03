import 'package:flutter/material.dart';

import '../logic/festival_map.dart';
import '../logic/local_places.dart';
import '../models/local_place.dart';
import '../theme.dart';
import 'festival_map.dart';

/// 특별한 제주 지도: 문화생활 지도(FestivalMap — 직접 그린 제주도 그림)에 칸 색 핀을 꽂습니다.
/// 오늘 서는 장은 크게. 핀을 누르면 아래에서 말풍선(이름 · 주소 · 한 줄 → 자세히 보기)이 올라옵니다.
class LocalMap extends StatelessWidget {
  const LocalMap({super.key, required this.places, required this.today, this.onDetail});
  final List<LocalPlace> places;
  final String today;
  final ValueChanged<String>? onDetail;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).width >= 768 ? 480 : 360,
        child: FestivalMap(pins: localPins(places, today), onPin: (pin) => showLocalPin(context, pin, onDetail)),
      ),
    );
  }
}

/// 특별한 제주 핀 말풍선. 나만의 리스트 지도도 같은 말풍선을 씁니다.
void showLocalPin(BuildContext context, FestivalPin pin, ValueChanged<String>? onDetail) {
  final color = pin.section == null ? AppColors.primary : AppColors.local(pin.section!);
  showModalBottomSheet<void>(
    context: context,
    builder: (sheet) => SafeArea(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(pin.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            Text(pin.place, style: const TextStyle(color: AppColors.muted)),
            Text(
              pin.period,
              style: TextStyle(color: pin.big ? color : null, fontWeight: pin.big ? FontWeight.w700 : null),
            ),
            if (onDetail != null) ...[
              const SizedBox(height: 12),
              for (final link in pin.links)
                if (link.localId != null)
                  FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: color),
                    onPressed: () {
                      Navigator.pop(sheet);
                      onDetail(link.localId!);
                    },
                    child: Text(link.label),
                  ),
            ],
          ],
        ),
      ),
    ),
  );
}
