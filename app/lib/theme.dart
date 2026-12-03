import 'package:flutter/material.dart';

import 'models/festival.dart';
import 'models/local_place.dart';

/// 디자인 토큰(docs/design.md). 이 값 몇 개만 바꾸면 브랜드 색이 통째로 바뀝니다.
class AppColors {
  static const primary = Color(0xFFF26B1D); // 감귤 오렌지: 주요 버튼, 선택된 칩
  static const primaryDark = Color(0xFFD4560F); // 눌림
  static const secondary = Color(0xFF0F766E); // 바다 틸: 태그, 링크
  static const ink = Color(0xFF1F2430); // 본문 글자
  static const muted = Color(0xFF6B7280); // 보조 글자
  static const line = Color(0xFFD5E6F0); // 테두리
  static const skyTop = Color(0xFFFFF1E0); // 바탕 그라데이션 맨 위: 옅은 귤빛
  static const skyBottom = Color(0xFFE6F4DC); // 바탕 그라데이션 맨 아래: 옅은 연초록
  static const ollePath = Color(0xFFF1DFB8); // 맨 아래 그림의 올레길(흙길)
  static const olleBlue = Color(0xFF1D8FD8); // 올레길 리본 파랑(주황은 primary)

  /// 탭 바탕: 위 귤빛(해) → 가운데 하늘 → 아래 연초록(오름 · 땅). 웹 globals.css 의 body 와 같음
  static const skyGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [skyTop, sky, sky, skyBottom],
    stops: [0, 0.3, 0.7, 1],
  );
  static const sky = Color(0xFFEAF6FD); // 페이지 바탕: 맑은 하늘색(지도 바다보다 옅게)
  static const surface = Color(0xFFFFFFFF); // 카드 바탕

  // 홈 문화생활 지도 일러스트(웹 globals.css 의 --color-map-* 와 같은 값)
  static const mapSea = Color(0xFFCDEAF2); // 바다
  static const mapWave = Color(0xFFFFFFFF); // 물결 무늬
  static const mapBeach = Color(0xFFF7E8C3); // 섬 둘레 모래사장
  static const mapLand = Color(0xFFC4E5A5); // 섬 낮은 곳
  static const mapLandHigh = Color(0xFFABD78C); // 중산간
  static const mapLandTop = Color(0xFF92C875); // 한라산 둘레
  static const mapEdge = Color(0xFF7FB366); // 해안선
  static const mapMountain = Color(0xFF6F9B58); // 한라산 봉우리
  static const mapMe = Color(0xFF2F80ED); // 지도 위 내 위치 파란 점

  /// 분야 아홉 칸의 색: 지도 핀 · 범례 점 · 3 × 3 칸 아이콘이 같은 색(웹 globals.css 의 --genre-* 와 같은 값).
  /// 흰 아이콘이 잘 보이도록 진한 색으로 골랐습니다.
  static Color genre(FestivalGenre g) => switch (g) {
    FestivalGenre.art => const Color(0xFF8B5CF6), // 보라
    FestivalGenre.music => const Color(0xFFEC4899), // 분홍
    FestivalGenre.film => const Color(0xFFDC2626), // 빨강
    FestivalGenre.festival => const Color(0xFFF26B1D), // 감귤
    FestivalGenre.hobby => const Color(0xFFCA8A04), // 겨자
    FestivalGenre.space => const Color(0xFF92400E), // 갈색
    FestivalGenre.nature => const Color(0xFF16A34A), // 초록
    FestivalGenre.heritage => const Color(0xFF4B5563), // 회색
    FestivalGenre.popup => const Color(0xFF0891B2), // 청록
  };

  /// 특별한 제주 여섯 칸의 색: 칩 · 지도 핀 · 카드 아이콘 · 상세 띠(웹 globals.css 의 --local-* 와 같은 값)
  static Color local(LocalSection s) => switch (s) {
    LocalSection.market => const Color(0xFFF26B1D), // 오일장: 감귤
    LocalSection.oreum => const Color(0xFF16A34A), // 오름: 초록
    LocalSection.beach => const Color(0xFF0891B2), // 해수욕장: 청록
    LocalSection.olle => const Color(0xFF1D8FD8), // 올레길: 올레 리본 파랑
    LocalSection.food => const Color(0xFFDC2626), // 향토음식: 빨강
    LocalSection.myth => const Color(0xFF6D28D9), // 신화와 박물관: 짙은 보라
  };
}

class AppRadius {
  static const double card = 16;
  static const double pill = 999;
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.primary, brightness: Brightness.light).copyWith(
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    outline: AppColors.line,
  );
  const pill = StadiumBorder();
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.sky,
    // 글꼴은 앱에 함께 넣은 Pretendard 를 씁니다. (pubspec.yaml 의 fonts)
    fontFamily: 'Pretendard',
    // textTheme 은 따로 주지 않습니다. (기본 글자색은 위 colorScheme 의 onSurface 에서 옵니다)
    // Typography.xxx 를 넣으면 그 안의 Roboto 글꼴이 fontFamily 를 덮어써 한글 너비가 틀어집니다.
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.sky,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(pill),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.pressed) ? AppColors.primaryDark : AppColors.primary,
        ),
        foregroundColor: const WidgetStatePropertyAll(Colors.white),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20, vertical: 14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(pill),
        side: const WidgetStatePropertyAll(BorderSide(color: AppColors.line)),
        foregroundColor: const WidgetStatePropertyAll(AppColors.ink),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20, vertical: 14)),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(side: BorderSide(color: AppColors.line)),
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.primary,
      // 칩 글자 스타일에는 글꼴과 크기를 꼭 함께 적습니다.
      // 색만 적으면 칩이 기본 글꼴로 너비를 재서, 웹 실행에서 한글이 잘려 보입니다.
      labelStyle: const TextStyle(fontFamily: 'Pretendard', fontSize: 14, color: AppColors.ink),
      secondaryLabelStyle: const TextStyle(fontFamily: 'Pretendard', fontSize: 14, color: Colors.white),
      checkmarkColor: Colors.white,
      showCheckmark: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.primary.withValues(alpha: 0.15),
    ),
  );
}
