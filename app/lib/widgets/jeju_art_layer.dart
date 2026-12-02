// 직접 그린 귀여운 제주도(웹 components/JejuIllustration.tsx 를 옮김). flutter_map 의 한 층으로 넣습니다.
// 바다(지도 바탕색) 위에 물결 → 모래사장 → 섬(낮은 곳 · 중산간 · 한라산 둘레 세 겹) → 읍면동 경계 → 작은 섬 순서로 그립니다.
// 지도가 움직일 때마다 위도 · 경도를 화면 좌표로 다시 바꿔 그려서, 핀과 그림이 늘 같은 자리에 있습니다.
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' show LatLng; // latlong2 의 Path 와 그림용 Path 가 이름이 같아서 LatLng 만

import '../logic/jeju_art.dart';
import '../logic/jeju_regions.dart';
import '../theme.dart';

class JejuArtLayer extends StatelessWidget {
  const JejuArtLayer({super.key});

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    return MobileLayerTransformer(
      child: CustomPaint(size: Size.infinite, painter: _JejuArtPainter(camera)),
    );
  }
}

class _JejuArtPainter extends CustomPainter {
  _JejuArtPainter(this.camera);
  final MapCamera camera;

  Offset _xy(LatLng p) => camera.getOffsetFromOrigin(p);

  Path _island() {
    final points = jejuCoastline.map(_xy).toList();
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final (c1, c2, end) in smoothSegments(points)) {
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
    }
    return path..close();
  }

  Path _lines(List<List<LatLng>> lines) {
    final path = Path();
    for (final line in lines) {
      final first = _xy(line.first);
      path.moveTo(first.dx, first.dy);
      for (final p in line.skip(1)) {
        final o = _xy(p);
        path.lineTo(o.dx, o.dy);
      }
    }
    return path;
  }

  /// Flutter 에는 점선 그리기가 없어서, 선을 [dash] 길이만큼 그리고 [gap] 만큼 건너뛰며 잘라 냅니다.
  Path _dashed(Path source, double dash, double gap) {
    final out = Path();
    for (final metric in source.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += dash + gap) {
        out.addPath(metric.extractPath(d, d + dash), Offset.zero);
      }
    }
    return out;
  }

  Paint _stroke(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..color = color
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    // 물결 "︶︶︶"
    final wave = _stroke(AppColors.mapWave.withValues(alpha: 0.8), 2.5);
    for (final at in waves) {
      final o = _xy(at);
      final path = Path()..moveTo(o.dx - 18, o.dy);
      for (var i = 0; i < 3; i++) {
        final x = o.dx - 18 + i * 12;
        path.quadraticBezierTo(x + 3, o.dy + (i.isEven ? 6 : -6), x + 6, o.dy);
        path.quadraticBezierTo(x + 9, o.dy + (i.isEven ? -6 : 6), x + 12, o.dy);
      }
      canvas.drawPath(path, wave);
    }

    final island = _island();
    // 모래사장: 섬보다 굵은 선을 먼저 깔아 둘레에 띠가 생기게
    canvas.drawPath(island, Paint()..color = AppColors.mapBeach);
    canvas.drawPath(island, _stroke(AppColors.mapBeach, 9));
    canvas.drawPath(island, Paint()..color = AppColors.mapLand);
    canvas.drawPath(island, _stroke(AppColors.mapEdge, 1.5));

    // 한라산 쪽으로 오므린 섬 모양을 겹쳐 가운데로 갈수록 진해지는 언덕처럼
    final peak = _xy(hallasan);
    for (final (scale, color) in [(0.62, AppColors.mapLandHigh), (0.32, AppColors.mapLandTop)]) {
      final m = Matrix4.identity()
        ..translateByDouble(peak.dx, peak.dy, 0, 1)
        ..scaleByDouble(scale, scale, 1, 1)
        ..translateByDouble(-peak.dx, -peak.dy, 0, 1);
      canvas.drawPath(island.transform(m.storage), Paint()..color = color);
    }

    // 읍면동 경계: 흰 점선. 실제 해안보다 길게 만든 선을 손그림 섬 모양으로 잘라 냅니다. 동 경계는 확대했을 때만.
    canvas.save();
    canvas.clipPath(island);
    if (camera.zoom >= dongZoom) {
      canvas.drawPath(_dashed(_lines(dongLines), 2, 4), _stroke(Colors.white.withValues(alpha: 0.8), 1));
    }
    canvas.drawPath(_dashed(_lines(eupmyeonLines), 5, 4), _stroke(Colors.white.withValues(alpha: 0.95), 1.8));
    canvas.restore();

    // 작은 섬
    for (final islet in islets) {
      final c = _xy(islet.center);
      final rx = (_xy(LatLng(islet.center.latitude, islet.center.longitude + islet.radius.lng)) - c).dx;
      final ry = (c - _xy(LatLng(islet.center.latitude + islet.radius.lat, islet.center.longitude))).dy;
      final rect = Rect.fromCenter(center: c, width: rx * 2, height: ry * 2);
      canvas.drawOval(rect, Paint()..color = AppColors.mapLand);
      canvas.drawOval(rect, _stroke(AppColors.mapBeach, 4));
    }
  }

  @override
  bool shouldRepaint(_JejuArtPainter old) => old.camera != camera;
}

/// 한라산 봉우리(동글한 산 + 하얀 눈 모자). 확대해도 크기가 같은 표시로 지도에 얹습니다.
class HallasanMark extends StatelessWidget {
  const HallasanMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      CustomPaint(size: const Size(56, 34), painter: _MountainPainter()),
      const MapLabelText('한라산', kind: LabelKind.place),
    ]);
  }
}

class _MountainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // 웹 HallasanMark 의 viewBox(-40 -30 80 48)를 그대로 옮긴 좌표
    canvas.scale(size.width / 80, size.height / 48);
    canvas.translate(40, 30);
    final mountain = Path()
      ..moveTo(-38, 12)
      ..cubicTo(-26, 0, -16, -22, 0, -26)
      ..cubicTo(16, -22, 26, 0, 38, 12)
      ..quadraticBezierTo(0, 18, -38, 12)
      ..close();
    canvas.drawPath(mountain, Paint()..color = AppColors.mapMountain);
    final snow = Path()
      ..moveTo(-12, -16)
      ..cubicTo(-8, -29.5, 8, -29.5, 12, -16)
      ..lineTo(8, -12)
      ..lineTo(4, -15)
      ..lineTo(0, -11)
      ..lineTo(-4, -15)
      ..lineTo(-8, -12)
      ..close();
    canvas.drawPath(snow, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(_MountainPainter old) => false;
}

/// 지도 이름표 글자(흰 테두리 글자라 그림 위에서도 잘 읽힘). 웹 globals.css 의 .map-label--* 와 같은 크기.
class MapLabelText extends StatelessWidget {
  const MapLabelText(this.text, {super.key, required this.kind});
  final String text;
  final LabelKind kind;

  @override
  Widget build(BuildContext context) {
    final (size, weight, color) = switch (kind) {
      LabelKind.city => (15.0, FontWeight.w800, AppColors.ink),
      LabelKind.place || LabelKind.region => (11.0, FontWeight.w800, AppColors.ink),
      LabelKind.district || LabelKind.dong => (10.0, FontWeight.w700, AppColors.muted),
    };
    const halo = Shadow(color: Colors.white, blurRadius: 3);
    return Opacity(
      opacity: 0.75,
      child: Text(
        text,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.visible,
        textScaler: TextScaler.noScaling, // 큰 글씨 설정에서도 지도 위 글자가 서로 덮지 않게
        style: TextStyle(
          fontSize: size,
          fontWeight: weight,
          color: color,
          letterSpacing: kind == LabelKind.city ? 1.2 : 0,
          shadows: const [halo, halo, halo],
        ),
      ),
    );
  }
}
