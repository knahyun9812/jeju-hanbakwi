import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/festival.dart';
import '../theme.dart';

/// 홈 화면을 하나의 세상처럼 꾸미는 바탕 그림. 한곳에 몰지 않고 세 조각으로 나눠 화면 위 · 가운데 · 아래에 깝니다.
///  - [CoverScene.sky] (표지, 맨 위): 해 · 구름(날씨), 축제 팡파레 · 전시 팔레트 · 영화 슬레이트
///  - [CoverScene.person] (분야 3 × 3 옆): 책(문화공간)을 들고 걷는 사람과 떠다니는 음표(공연·음악). 분야를 고르는 사람
///  - [CoverScene.ground] (맨 아래): 바다 · 오름 · 길, 길가의 나무(자연·야외) · 팝업 가게
/// 웹 components/CoverScene.tsx 와 같은 좌표(340 × 230)를 쓰고, 조각마다 보이는 칸만 잘라 보여 줍니다.
///
/// 따로 떼어 놓은 그림이 아니라 바탕이라, 색을 옅게 하고 가장자리를 투명하게 흐려(사람은 또렷하게)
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
    CoverPart.person: Rect.fromLTWH(86, 48, 120, 128),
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
    return ExcludeSemantics(child: part == CoverPart.person ? scene : _Fade(child: scene));
  }

  /// 그림 위 아이콘들. t 는 0 ~ 1 로 도는 시계(7.2초 한 바퀴)
  List<Widget> _icons(CoverPart part, double t) {
    // 앞 물건은 조금만 투명하게(웹 <g opacity="0.85">)
    Widget at(double x, double y, IconData icon, double size, Color color) => Positioned(
      left: x,
      top: y,
      child: Icon(icon, size: size, color: color.withValues(alpha: 0.85)),
    );
    return switch (part) {
      // 하늘: 구름(날씨) · 축제 팡파레(톡톡 터지듯) · 팔레트 · 영화 슬레이트. 제목 글자와 겹치지 않게 오른쪽 · 위에
      CoverPart.sky => [
        at(232, 44, Icons.cloud_outlined, 42, AppColors.mapSea),
        at(176, 14, Icons.cloud_outlined, 26, AppColors.mapSea),
        _pop(at(110, 12, Icons.celebration, 30, AppColors.genre(FestivalGenre.festival)), t, 0),
        _pop(at(214, 88, Icons.celebration, 22, AppColors.genre(FestivalGenre.festival)), t, 2 / 3),
        at(160, 118, Icons.palette, 22, AppColors.genre(FestivalGenre.art)),
        at(290, 104, Icons.movie_outlined, 20, AppColors.genre(FestivalGenre.film)),
      ],
      // 사람이 손에 든 책 · 주변을 떠다니는 음표
      CoverPart.person => [
        at(152, 124, Icons.menu_book, 22, AppColors.genre(FestivalGenre.space)),
        _float(at(96, 76, Icons.music_note, 20, AppColors.genre(FestivalGenre.music)), t, 0),
        _float(at(150, 58, Icons.music_note, 24, AppColors.genre(FestivalGenre.music)), t, 0.25),
        _float(at(182, 96, Icons.music_note, 16, AppColors.genre(FestivalGenre.music)), t, 0.5),
      ],
      // 길가: 팝업 가게 간판 · 나무
      CoverPart.ground => [
        at(263, 118, Icons.storefront, 32, AppColors.genre(FestivalGenre.popup)),
        at(8, 124, Icons.park, 38, AppColors.genre(FestivalGenre.nature)),
        at(52, 134, Icons.forest, 30, AppColors.genre(FestivalGenre.nature)),
        at(200, 134, Icons.park, 30, AppColors.genre(FestivalGenre.nature)),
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

/// 네 가장자리를 투명하게 흐려 바탕에 녹입니다(웹 globals.css 의 .cover-scene mask 와 같은 비율).
class _Fade extends StatelessWidget {
  const _Fade({required this.child});
  final Widget child;

  static Shader _shader(Rect r, Alignment from, Alignment to, List<double> stops) => LinearGradient(
    begin: from,
    end: to,
    colors: const [Colors.transparent, Colors.black, Colors.black, Colors.transparent],
    stops: stops,
  ).createShader(r);

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (r) => _shader(r, Alignment.topCenter, Alignment.bottomCenter, const [0, 0.22, 0.72, 1]),
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (r) => _shader(r, Alignment.centerLeft, Alignment.centerRight, const [0, 0.12, 0.88, 1]),
        child: child,
      ),
    );
  }
}

/// 도형 부분: 하늘 조각은 해, 사람 조각은 걷는 사람, 땅 조각은 바다 · 오름 · 길(아주 옅게) → 팝업 가게
class _ScenePainter extends CustomPainter {
  const _ScenePainter(this.part);
  final CoverPart part;

  @override
  void paint(Canvas canvas, Size size) {
    Paint fill(Color c) => Paint()..color = c;
    if (part == CoverPart.sky) {
      canvas.drawCircle(const Offset(296, 52), 22, fill(AppColors.primary.withValues(alpha: 0.35)));
      return;
    }
    if (part == CoverPart.person) {
      _person(canvas, size);
      return;
    }

    // 뒤 풍경은 반쯤 투명하게(웹 <g opacity="0.5">)
    canvas.saveLayer(Offset.zero & size, Paint()..color = const Color(0x80000000));
    canvas.drawRect(const Rect.fromLTWH(-40, 134, 420, 26), fill(AppColors.mapSea));
    canvas.drawOval(Rect.fromCenter(center: const Offset(75, 160), width: 230, height: 180), fill(AppColors.mapLand));
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(195, 160), width: 150, height: 116),
      fill(AppColors.mapLandHigh),
    );
    canvas.drawRect(const Rect.fromLTWH(-40, 160, 420, 70), fill(AppColors.line));
    final dash = Paint()
      ..color = AppColors.surface
      ..strokeWidth = 3;
    for (var x = -40.0; x < 380; x += 34) {
      canvas.drawLine(Offset(x, 196), Offset(x + 18, 196), dash);
    }
    canvas.restore();

    // 앞 물건은 조금만 투명하게(웹 <g opacity="0.85">)
    canvas.saveLayer(Offset.zero & size, Paint()..color = const Color(0xD9000000));
    final popup = AppColors.genre(FestivalGenre.popup);
    final border = Paint()
      ..color = popup
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    // 팝업 가게: 흰 몸체 + 청록 · 흰 줄무늬 차양
    canvas.drawRect(const Rect.fromLTWH(244, 100, 74, 62), fill(AppColors.surface));
    canvas.drawRect(const Rect.fromLTWH(244, 100, 74, 62), border);
    const stripes = 8;
    const stripe = 82 / stripes;
    for (var i = 0; i < stripes; i++) {
      canvas.drawRect(Rect.fromLTWH(240 + stripe * i, 86, stripe, 16), fill(i.isEven ? popup : AppColors.surface));
    }
    canvas.drawRRect(RRect.fromLTRBR(240, 86, 322, 102, const Radius.circular(3)), border);
    canvas.restore();
  }

  /// 걷는 사람: 머리 · 몸 · 팔 · 다리(조금만 투명하게, 웹 <g opacity="0.85">)
  void _person(Canvas canvas, Size size) {
    canvas.saveLayer(Offset.zero & size, Paint()..color = const Color(0xD9000000));
    final body = Paint()
      ..color = AppColors.ink
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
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
