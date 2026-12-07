import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/festival.dart';
import '../models/local_place.dart';
import '../theme.dart';

/// 홈 화면을 하나의 세상처럼 꾸미는 바탕 그림. 한곳에 몰지 않고 세 조각으로 나눠 화면 위 · 가운데 · 아래에 깝니다.
///  - [CoverScene.sky] (표지, 맨 위): 해 · 구름(날씨), 축제 팡파레 · 체험 카메라
///  - [CoverScene.person] (분야 3 × 3 옆): 걷는 사람과 떠다니는 음표(공연·음악) · 전시 팔레트 · 영화 슬레이트 · 신화 가면
///  - [CoverScene.ground] (맨 아래): 바다 · 오름 · 구불구불한 올레길(파랑 · 주황 리본), 나무(자연·야외) · 팝업 가게 · 옛 건물(전통·역사)
///    + 책(문화공간) · 특별한 제주 칸 그림(파도 · 산 · 발자국 · 장바구니 · 국그릇)을 그 칸 색([AppColors.local])으로
/// 웹 components/CoverScene.tsx 와 같은 좌표(340 × 230)를 쓰고, 조각마다 보이는 칸만 잘라 보여 줍니다.
///
/// 그림은 흐리지 않고 또렷하게 두고, 홈 바탕색 그라데이션(위 귤빛 → 하늘 → 아래 연초록)이 세상을 이어 줍니다.
/// 하늘색 바탕에 녹입니다. 물건 색은 분야 색([AppColors.genre])이라 지도 핀 · 3 × 3 칸과 같은 색으로 읽힙니다.
/// 사람 · 해 · 오름은 직접 그린 도형, 나머지는 Material Icons(Apache 2.0, 출처 표기 필요 없음)입니다.
/// 기기에서 "동작 줄이기"를 켜면 음표 · 팡파레가 멈춥니다.
enum CoverPart { sky, person, ground }

class CoverScene extends StatefulWidget {
  const CoverScene.sky({super.key}) : part = CoverPart.sky;
  const CoverScene.person({super.key}) : part = CoverPart.person;
  const CoverScene.ground({super.key}) : part = CoverPart.ground;

  final CoverPart part;

  /// 그림 좌표의 폭 · 높이(웹 예전 한 장짜리 viewBox 와 같음)
  static const width = 340.0;
  static const height = 230.0;

  /// 조각마다 보이는 칸(웹 viewBox 와 같음)
  static const _views = {
    CoverPart.sky: Rect.fromLTWH(0, 0, 340, 150),
    // 3 × 3 과 나란히 서도록 세로로 긴 칸
    CoverPart.person: Rect.fromLTWH(100, 10, 90, 168),
    CoverPart.ground: Rect.fromLTWH(-30, 64, 400, 166),
  };

  /// 이 조각의 폭 ÷ 높이(놓을 자리 높이를 셀 때 씀)
  double get aspectRatio => _views[part]!.width / _views[part]!.height;

  @override
  State<CoverScene> createState() => _CoverSceneState();
}

class _CoverSceneState extends State<CoverScene> with SingleTickerProviderStateMixin {
  // 음표(2.4초) · 팡파레(1.8초)를 컨트롤러 하나로 돌리려고 두 주기의 최소공배수 7.2초로 둡니다.
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 7200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 땅은 움직이는 것이 없어 시계를 돌리지 않습니다.
    if (MediaQuery.of(context).disableAnimations || widget.part == CoverPart.ground) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 꾸밈 그림이라 화면 낭독기는 건너뜁니다(뜻은 제목 · 소개 글이 전함).
    final part = widget.part;
    final view = CoverScene._views[part]!;
    // 340 × 230 그림 전체를 그리고, 보이는 칸만큼 왼쪽 · 위로 밀어 잘라 냅니다.
    final scene = AspectRatio(
      aspectRatio: widget.aspectRatio,
      child: ClipRect(
        child: FittedBox(
          child: SizedBox(
            width: view.width,
            height: view.height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: -view.left,
                  top: -view.top,
                  width: CoverScene.width,
                  height: CoverScene.height,
                  child: AnimatedBuilder(
                    animation: _clock,
                    builder: (context, _) => Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(child: CustomPaint(painter: _ScenePainter(part))),
                        ..._icons(part, _clock.value),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return ExcludeSemantics(child: scene);
  }

  /// 그림 위 아이콘들. t 는 0 ~ 1 로 도는 시계(7.2초 한 바퀴)
  List<Widget> _icons(CoverPart part, double t) {
    // 앞 물건은 조금만 투명하게(웹 <g opacity="0.85">)
    Widget at(double x, double y, IconData icon, double size, Color color) => Positioned(
      left: x,
      top: y,
      child: Icon(icon, size: size, color: color),
    );
    return switch (part) {
      // 하늘: 구름(날씨) · 축제 팡파레(톡톡 터지듯) · 카메라. 제목 글자와 겹치지 않게 오른쪽 · 위에
      CoverPart.sky => [
        at(246, 49, Icons.cloud_outlined, 42, AppColors.mapSea),
        at(209, 31, Icons.cloud_outlined, 26, AppColors.mapSea),
        _pop(at(155, 85, Icons.celebration, 30, AppColors.genre(FestivalGenre.festival)), t, 0),
        _pop(at(319, 18, Icons.celebration, 13, AppColors.genre(FestivalGenre.festival)), t, 2 / 3),
        // 체험·취미는 가위 대신 여행 체험 느낌의 카메라
        at(3, 32, Icons.photo_camera_outlined, 22, AppColors.genre(FestivalGenre.hobby)),
      ],
      // 걷는 사람 주변: 떠다니는 음표 · 팔레트 · 영화 슬레이트 · 신화 가면
      CoverPart.person => [
        at(155, 105, Icons.palette, 22, AppColors.genre(FestivalGenre.art)),
        at(116, 115, Icons.movie_outlined, 20, AppColors.genre(FestivalGenre.film)),
        at(115, 46, Icons.theater_comedy, 18, AppColors.local(LocalSection.myth)),
        _float(at(171, 63, Icons.music_note, 20, AppColors.genre(FestivalGenre.music)), t, 0),
        _float(at(163, 13, Icons.music_note, 24, AppColors.genre(FestivalGenre.music)), t, 0.25),
        _float(at(101, 88, Icons.music_note, 16, AppColors.genre(FestivalGenre.music)), t, 0.5),
      ],
      // 길가: 팝업 가게 · 나무 · 옛 건물 · 책과 특별한 제주 칸 그림
      CoverPart.ground => [
        // 바다 위로 보이지 않게, 올레길 바로 옆 길가에 둡니다
        at(234, 164, Icons.storefront, 30, AppColors.genre(FestivalGenre.popup)),
        at(-21, 129, Icons.park, 38, AppColors.genre(FestivalGenre.nature)),
        at(103, 132, Icons.forest, 30, AppColors.genre(FestivalGenre.nature)),
        at(205, 132, Icons.park, 30, AppColors.genre(FestivalGenre.nature)),
        at(-18, 167, Icons.account_balance, 30, AppColors.genre(FestivalGenre.heritage)),
        // 특별한 제주 칸: 바다엔 파도, 큰 산(오름), 올레길 위엔 발자국, 길가엔 장바구니(오일장) · 국그릇(향토음식)
        at(298, 127, Icons.waves, 41, AppColors.local(LocalSection.beach)),
        at(14, 82, Icons.landscape, 90, AppColors.local(LocalSection.oreum)),
        at(135, 176, Icons.directions_walk, 18, AppColors.local(LocalSection.olle)),
        at(42, 191, Icons.shopping_basket, 31, AppColors.local(LocalSection.market)),
        at(330, 186, Icons.ramen_dining, 27, AppColors.local(LocalSection.food)),
        // 책(문화공간)은 사람 손에서 내려 길가에
        at(184, 193, Icons.menu_book, 28, AppColors.genre(FestivalGenre.space)),
      ],
    };
  }

  /// 0 → 1 → 0 으로 부드럽게 오가는 값(웹 keyframes 의 0% · 50% · 100%)
  static double _wave(double phase) => (1 - math.cos(2 * math.pi * phase)) / 2;

  /// 음표: 2.4초마다 6만큼 떠올랐다 내려오며 살짝 흔들림
  Widget _float(Widget w, double t, double delay) {
    final p = w as Positioned;
    final s = _wave((t * 3 + delay) % 1);
    return Positioned(
      left: p.left,
      top: p.top! - 6 * s,
      child: Transform.rotate(angle: (-8 + 14 * s) * math.pi / 180, child: p.child),
    );
  }

  /// 팡파레: 1.8초마다 살짝 커졌다 작아짐
  Widget _pop(Widget w, double t, double delay) {
    final p = w as Positioned;
    final s = _wave((t * 4 + delay) % 1);
    return Positioned(
      left: p.left,
      top: p.top,
      child: Transform.rotate(
        angle: (-6 + 10 * s) * math.pi / 180,
        child: Transform.scale(scale: 1 + 0.12 * s, child: p.child),
      ),
    );
  }
}

/// 도형 부분: 하늘 조각은 해, 사람 조각은 걷는 사람, 땅 조각은 바다 · 오름 · 올레길
class _ScenePainter extends CustomPainter {
  const _ScenePainter(this.part);
  final CoverPart part;

  @override
  void paint(Canvas canvas, Size size) {
    Paint fill(Color c) => Paint()..color = c;
    if (part == CoverPart.sky) {
      canvas.drawCircle(const Offset(296, 52), 22, fill(AppColors.primary));
      return;
    }
    if (part == CoverPart.person) {
      _person(canvas, size);
      return;
    }

    canvas.drawRect(const Rect.fromLTWH(-40, 134, 420, 26), fill(AppColors.mapSea));
    canvas.drawOval(Rect.fromCenter(center: const Offset(75, 160), width: 230, height: 180), fill(AppColors.mapLand));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(195, 160), width: 150, height: 116),
      fill(AppColors.mapLandHigh),
    );
    canvas.drawRect(const Rect.fromLTWH(-40, 160, 420, 70), fill(AppColors.mapLand));
    // 올레길: 반듯한 도로 대신 구불구불한 흙길(웹 path 의 C · S 곡선과 같은 점)
    final olle = Path()
      ..moveTo(-40, 214)
      ..cubicTo(30, 214, 60, 186, 130, 190)
      ..cubicTo(200, 194, 230, 218, 300, 200)
      ..cubicTo(370, 182, 360, 186, 380, 186)
      ..lineTo(420, 186);
    canvas.drawPath(
      olle,
      Paint()
        ..color = AppColors.ollePath
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round,
    );
    // 올레길 표시: 길가 기둥에 묶은 파랑 · 주황 리본
    final pole = Paint()
      ..color = AppColors.ink
      ..strokeWidth = 1.5;
    for (final (x, y) in const [(96.0, 186.0), (316.0, 180.0)]) {
      canvas.drawLine(Offset(x, y), Offset(x, y - 18), pole);
      canvas.drawRect(Rect.fromLTWH(x, y - 18, 9, 3), fill(AppColors.olleBlue));
      canvas.drawRect(Rect.fromLTWH(x, y - 14, 9, 3), fill(AppColors.primary));
    }
  }

  /// 걷는 사람: 머리 · 몸 · 팔 · 다리
  void _person(Canvas canvas, Size size) {
    final body = Paint()
      ..color = AppColors.ink
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    // 예전 좌표에서 오른쪽 2 · 위로 16 옮김(웹 translate(2 -16) 과 같음)
    canvas.save();
    canvas.translate(2, -16);
    canvas.drawLine(const Offset(145, 122), const Offset(141, 146), body);
    canvas.drawLine(const Offset(144, 128), const Offset(131, 143), body);
    canvas.drawLine(const Offset(144, 128), const Offset(158, 137), body);
    canvas.drawLine(const Offset(141, 146), const Offset(131, 170), body);
    canvas.drawLine(const Offset(141, 146), const Offset(154, 168), body);
    canvas.drawCircle(const Offset(147, 111), 9, Paint()..color = AppColors.ink);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ScenePainter oldDelegate) => oldDelegate.part != part;
}
