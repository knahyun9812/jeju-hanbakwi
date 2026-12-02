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
  'theater': Icons.local_activity, // 공연(입장권)
  'trophy': Icons.emoji_events, // 스포츠 대회
};

/// 모르는 이름이면 별 모양으로 그립니다(서버가 새 그림 이름을 더해도 앱이 죽지 않게).
IconData festivalIcon(String name) => _festivalIcons[name] ?? Icons.star_outline;

/// 분야 버튼 그림(지도 핀과 같은 픽토그램)
IconData kindIcon(FestivalKind kind) => festivalIcon(switch (kind) {
      FestivalKind.exhibition => 'palette',
      FestivalKind.popup => 'store',
      FestivalKind.festival => 'blossom',
      FestivalKind.performance => 'theater',
      FestivalKind.sport => 'trophy',
    });
