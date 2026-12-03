import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../controllers/my_location_controller.dart';
import '../logic/festival_map.dart';
import '../logic/jeju_art.dart';
import '../logic/my_location.dart';
import '../theme.dart';
import 'festival_icons.dart';
import 'jeju_art_layer.dart';
import 'my_location_widgets.dart';

/// 제주 문화생활 지도 — 지도 타일 대신 직접 그린 제주도 그림(JejuArtLayer) 위에 핀을 꽂습니다.
/// 웹 components/FestivalMap.tsx 와 같은 핀: 모양은 축제 = 동그라미, 날짜가 정해진 팝업 · 전시 · 공연 = 둥근 네모.
/// 색은 분야(AppColors.genre), 시기는 크기(이번 달 크게) · 흐림(두 달 뒤부터). 핀을 누르면 [onPin].
/// 제주도 밖으로는 끌고 나갈 수 없고(가운데가 제주도 안), 처음 크기(제주도 전체)보다 더 축소되지 않습니다.
/// 처음엔 제주 전체로 그리고, 내 위치가 제주 안이면 그 주변으로 확대합니다(웹 MyLocationLayer 와 같음).
class FestivalMap extends StatefulWidget {
  const FestivalMap({super.key, required this.pins, required this.onPin, this.locator});
  final List<FestivalPin> pins;
  final ValueChanged<FestivalPin> onPin;

  /// 위치를 얻는 방법(테스트에서 가짜를 넣음). 없으면 휴대폰 위치
  final Locator? locator;

  @override
  State<FestivalMap> createState() => _FestivalMapState();
}

class _FestivalMapState extends State<FestivalMap> {
  final _map = MapController();
  late final _me = MyLocationController(locator: widget.locator);
  bool _ready = false; // 지도가 화면에 그려졌는지(그 전엔 옮길 수 없음)
  bool _started = false; // 첫 위치로 한 번 옮겼는지. 그 뒤엔 사용자가 옮긴 화면을 건드리지 않습니다.
  double _fit = 9; // 제주 전체가 들어오는 확대 단계(화면 크기로 계산)

  @override
  void initState() {
    super.initState();
    _me.addListener(_onLocation);
    _me.locate();
  }

  @override
  void dispose() {
    _me.dispose();
    _map.dispose();
    super.dispose();
  }

  void _onLocation() {
    setState(() {});
    _moveToStart();
  }

  void _moveToStart() {
    if (_started || !_ready || _me.location == null) return;
    _started = true;
    if (_me.view case NearView(:final at, :final zoom)) _map.move(at, zoom);
  }

  Future<void> _goToMe() async {
    final next = startView(await _me.locate());
    if (!mounted) return;
    if (next case NearView(:final at, :final zoom)) _map.move(at, zoom);
  }

  void _goToAll() => _map.move(jejuCenter, _fit);

  @override
  Widget build(BuildContext context) {
    const b = jejuIslandBounds;
    final view = _me.view;
    final message = startViewMessage(view);
    return LayoutBuilder(
      builder: (context, constraints) {
        // 화면 크기마다 "제주도 전체가 꼭 들어오는" 단계가 달라서 그때그때 계산합니다.
        _fit = fitZoom(constraints.biggest);
        return Stack(
          children: [
            FlutterMap(
              mapController: _map,
              options: MapOptions(
                initialCenter: jejuCenter,
                initialZoom: _fit,
                minZoom: _fit,
                maxZoom: mapMaxZoom,
                backgroundColor: AppColors.mapSea, // 그림 밖은 모두 바다 — 육지는 그리지 않습니다
                cameraConstraint: CameraConstraint.containCenter(
                  bounds: LatLngBounds(LatLng(b.south, b.west), LatLng(b.north, b.east)),
                ),
                onMapReady: () {
                  _ready = true;
                  _moveToStart();
                },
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
                    for (final pin in widget.pins)
                      Marker(
                        point: LatLng(pin.lat, pin.lng),
                        width: 40,
                        height: 40,
                        child: GestureDetector(
                          onTap: () => widget.onPin(pin),
                          child: Center(child: PinMark(pin: pin)),
                        ),
                      ),
                    if (view case NearView(:final at))
                      Marker(point: at, width: 32, height: 32, child: const MyLocationDot()),
                  ],
                ),
              ],
            ),
            Positioned(
              top: 8,
              right: 8,
              child: MyLocationButtons(onMe: _goToMe, onAll: _goToAll),
            ),
            if (message != null) Positioned(left: 8, bottom: 8, child: MapMessage(message)),
          ],
        );
      },
    );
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
            child: IgnorePointer(
              child: Center(child: MapLabelText(label.text, kind: label.kind)),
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
    final size = pin.status == PinStatus.now || pin.big ? 38.0 : 30.0; // 이번 달에 열리는 곳 · 오늘 서는 장은 크게
    // 두 달 뒤부터 열리는 곳은 흐리게(웹 .map-pin--faded)
    return Tooltip(
      message: pin.name,
      child: Opacity(
        opacity: pin.status == PinStatus.later ? 0.5 : 1,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            // 특별한 제주 핀은 칸 색, 문화생활 핀은 분야 색
            color: pin.section != null ? AppColors.local(pin.section!) : AppColors.genre(pin.genre),
            shape: pin.square ? BoxShape.rectangle : BoxShape.circle,
            borderRadius: pin.square ? BorderRadius.circular(8) : null,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 4, offset: Offset(0, 1))],
          ),
          child: Icon(festivalIcon(pin.icon), size: size * 0.55, color: Colors.white),
        ),
      ),
    );
  }
}
