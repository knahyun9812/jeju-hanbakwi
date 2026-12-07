import 'package:flutter/material.dart';

import '../models/festival.dart';

/// 픽토그램 이름(서버의 icon) → 실제 아이콘. 지도 핀과 카드가 함께 씁니다.
/// 웹은 lucide 아이콘을 쓰고, 앱은 Flutter 에 들어 있는 Material 아이콘에서 가장 비슷한 것을 골랐습니다.
const _festivalIcons = <String, IconData>{
  'blossom': Icons.local_florist, // 벚꽃
  'flower': Icons.filter_vintage, // 유채꽃 · 수국
  'wheat': Icons.grass, // 청보리 · 메밀
  'sprout': Icons.eco, // 고사리
  'waves': Icons.waves, // 해변 · 바다 축제
  'drama': Icons.theater_comedy, // 설화 · 전통 공연
  'music': Icons.music_note, // 거리 공연
  'landmark': Icons.account_balance, // 제주목 관아(옛 건물)
  'sparkles': Icons.auto_awesome, // 불꽃쇼 · 야경
  'fish': Icons.set_meal, // 부시리 · 자리돔
  'citrus': Icons.brightness_7, // 감귤(귤 단면)
  'store': Icons.storefront, // 팝업(기간 한정 가게)
  'palette': Icons.palette, // 전시
  'book': Icons.menu_book, // 서점 · 책방
  'library': Icons.local_library, // 도서관 · 복합문화공간
  'theater': Icons.local_activity, // 공연(입장권)
  'trophy': Icons.emoji_events, // 스포츠 대회
  // 특별한 제주(store · waves · landmark 는 위와 같은 그림을 씀)
  'mountain': Icons.landscape, // 오름
  'footprints': Icons.directions_walk, // 올레길
  'soup': Icons.ramen_dining, // 향토음식
};

/// 모르는 이름이면 별 모양으로 그립니다(서버가 새 그림 이름을 더해도 앱이 죽지 않게).
IconData festivalIcon(String name) => _festivalIcons[name] ?? Icons.star_outline;

/// 분야 아홉 칸 그림(웹 components/genreIcons.ts 와 같은 뜻)
IconData genreIcon(FestivalGenre genre) => switch (genre) {
      FestivalGenre.art => Icons.palette,
      FestivalGenre.music => Icons.music_note,
      FestivalGenre.film => Icons.movie_outlined,
      FestivalGenre.festival => Icons.celebration,
      FestivalGenre.hobby => Icons.photo_camera_outlined, // 체험 · 취미(홈 바탕 그림의 카메라와 같은 그림)
      FestivalGenre.space => Icons.menu_book, // 서점 · 복합문화공간
      FestivalGenre.nature => Icons.park,
      FestivalGenre.heritage => Icons.account_balance, // 옛 건물 · 향토문화
      FestivalGenre.popup => Icons.storefront,
    };
