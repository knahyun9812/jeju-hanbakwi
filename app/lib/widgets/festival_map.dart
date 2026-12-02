import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../logic/festival_map.dart';
import '../logic/jeju_art.dart';
import '../theme.dart';
import 'festival_icons.dart';
import 'jeju_art_layer.dart';

/// 핀 색: 이번 달 = 감귤, 다음 달 = 바다, 그 밖 = 회색 (웹 globals.css 의 .festival-pin--now 등과 같음)
Color pinColor(PinStatus status) => switch (status) {
      PinStatus.now => AppColors.primary,
      PinStatus.soon => AppColors.secondary,
      PinStatus.later => AppColors.muted,
    };

/// 제주 문화생활 지도 — 지도 타일 대신 직접 그린 제주도 그림(JejuArtLayer) 위에 핀을 꽂습니다.
/// 웹 components/FestivalMap.tsx 와 같은 핀: 모양은 축제 = 동그라미, 날짜가 정해진 팝업 · 전시 · 공연 = 둥근 네모.
/// 색은 열리는 시기. 핀을 누르면 [onPin].
/// 제주도 밖으로는 끌고 나갈 수 없고(가운데가 제주도 안), 처음 크기(제주도 전체)보다 더 축소되지 않습니다.
class FestivalMap extends StatelessWidget {
  const FestivalMap({super.key, required this.pins, required this.onPin});
  final List<FestivalPin> pins;
  final ValueChanged<FestivalPin> onPin;

  @override
  Widget build(BuildContext context) {
    const b = jejuIslandBounds;
    return LayoutBuilder(builder: (context, constraints) {
      // 화면 크기마다 "제주도 전체가 꼭 들어오는" 단계가 달라서 그때그때 계산합니다.
      final fit = fitZoom(constraints.biggest);
      return FlutterMap(
        options: MapOptions(
          initialCenter: jejuCenter,
          initialZoom: fit,
          minZoom: fit,
          maxZoom: mapMaxZoom,
          backgroundColor: AppColors.mapSea, // 그림 밖은 모두 바다 — 육지는 그리지 않습니다
          cameraConstraint: CameraConstraint.containCenter(
            bounds: LatLngBounds(LatLng(b.south, b.west), LatLng(b.north, b.east)),
          ),
          // 돌리기는 끄고, 마우스 휠로 페이지를 내리다 지도가 확대되지 않게 휠 확대도 끕니다.
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.all & ~InteractiveFlag.rotate & ~InteractiveFlag.scrollWheelZoom,
          ),
        ),
        children: [
          const JejuArtLayer(),
          const _LabelLayer(),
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
        ],
      );
    });
  }
}

/// 한라산 표시와 이름표(제주시 · 애월읍 · 노형동 …). 확대 단계가 바뀌면 다시 골라 그립니다.
class _LabelLayer extends StatelessWidget {
  const _LabelLayer();

  @override
  Widget build(BuildContext context) {
    final zoom = MapCamera.of(context).zoom;
    return MarkerLayer(
      markers: [
        // 산 아래쪽 가운데가 백록담 좌표에 오도록 아래로 조금 내려 놓습니다.
        const Marker(point: hallasan, width: 70, height: 52, alignment: Alignment(0, 0.15), child: HallasanMark()),
        for (final label in visibleLabels(zoom))
          Marker(
            point: label.at,
            width: 110,
            height: 22,
            child: IgnorePointer(child: Center(child: MapLabelText(label.text, kind: label.kind))),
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
