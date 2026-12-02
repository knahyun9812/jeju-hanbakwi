import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../logic/festival_map.dart';
import '../theme.dart';
import 'festival_icons.dart';

/// 핀 색: 이번 달 = 감귤, 다음 달 = 바다, 그 밖 = 회색 (웹 globals.css 의 .festival-pin--now 등과 같음)
Color pinColor(PinStatus status) => switch (status) {
      PinStatus.now => AppColors.primary,
      PinStatus.soon => AppColors.secondary,
      PinStatus.later => AppColors.muted,
    };

/// 제주 문화생활 지도(OpenStreetMap, 키 필요 없음). 웹 components/FestivalMap.tsx 와 같은 핀:
/// 모양은 축제 = 동그라미, 날짜가 정해진 팝업 · 전시 · 공연 = 둥근 네모. 색은 열리는 시기. 핀을 누르면 [onPin].
class FestivalMap extends StatelessWidget {
  const FestivalMap({super.key, required this.pins, required this.onPin});
  final List<FestivalPin> pins;
  final ValueChanged<FestivalPin> onPin;

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      options: MapOptions(
        // 제주도 전체가 한 화면에 들어오게
        initialCameraFit: CameraFit.bounds(
          bounds: LatLngBounds(LatLng(jejuBounds.south, jejuBounds.west), LatLng(jejuBounds.north, jejuBounds.east)),
          padding: const EdgeInsets.all(12),
        ),
        // 돌리기는 끄고, 마우스 휠로 페이지를 내리다 지도가 확대되지 않게 휠 확대도 끕니다.
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate & ~InteractiveFlag.scrollWheelZoom,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          // OSM 타일 서버는 앱을 알아볼 수 있는 이름을 요구합니다.
          userAgentPackageName: 'com.goldmagnet.jejuhanbakwi',
        ),
        MarkerLayer(
          markers: [
            // 목록 순서대로 그려서(later → soon → now) 이번 달 핀이 맨 위에 옵니다.
            for (final pin in pins)
              Marker(
                point: LatLng(pin.lat, pin.lng),
                width: 40,
                height: 40,
                child: GestureDetector(
                  onTap: () => onPin(pin),
                  child: Center(child: PinMark(pin: pin)),
                ),
              ),
          ],
        ),
        // 지도 타일 저작권 표시(OpenStreetMap 이용 조건). flutter_map 의 기본 표시는 한 줄이라
        // 좁은 화면 · 큰 글씨에서 넘치므로, 줄이 바뀔 수 있는 작은 글자로 직접 그립니다.
        Align(
          alignment: Alignment.bottomRight,
          child: Container(
            margin: const EdgeInsets.all(4),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            color: const Color(0xCCFFFFFF),
            child: const Text('© OpenStreetMap contributors', style: TextStyle(fontSize: 11, color: AppColors.ink)),
          ),
        ),
      ],
    );
  }
}

/// 핀 하나의 모양(지도와 범례가 함께 씀)
class PinMark extends StatelessWidget {
  const PinMark({super.key, required this.pin});
  final FestivalPin pin;

  @override
  Widget build(BuildContext context) {
    final size = pin.status == PinStatus.now ? 38.0 : 30.0; // 이번 달에 열리는 곳은 크게
    return Tooltip(
      message: pin.name,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: pinColor(pin.status),
          shape: pin.square ? BoxShape.rectangle : BoxShape.circle,
          borderRadius: pin.square ? BorderRadius.circular(8) : null,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 4, offset: Offset(0, 1))],
        ),
        child: Icon(festivalIcon(pin.icon), size: size * 0.55, color: Colors.white),
      ),
    );
  }
}
