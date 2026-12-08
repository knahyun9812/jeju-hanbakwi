import 'package:flutter/material.dart';

import '../logic/festivals.dart';
import '../models/festival.dart';
import '../theme.dart';
import 'festival_icons.dart';
import 'open_link.dart';

/// 카드 맨 위 사진(4:3). 사진 주소가 없거나 불러오지 못하면(인터넷 끊김, 사진 서버 오류)
/// docs/design.md 의 "대체 그림"(분류별 그라데이션 + 픽토그램)으로 바꿔 그려서 카드가 깨지지 않게 합니다.
class FestivalPhoto extends StatelessWidget {
  const FestivalPhoto({super.key, required this.festival, this.wide = false});
  final Festival festival;

  /// 작은 카드(MiniCard)용 낮은 16:9 칸. 한 장에 두 카드가 휴대폰 한 화면에 들어가게(웹 FestivalPhoto 의 wide)
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final image = festival.image;
    // 세로 포스터는 4:3 칸에 자르면 글자가 잘려서, 모래색 바탕 위에 통째로(contain) 놓습니다.
    final poster = isPoster(festival);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: AspectRatio(
        aspectRatio: wide ? 16 / 9 : 4 / 3,
        child: ColoredBox(
          color: AppColors.sky,
          child: image == null
              ? _Fallback(festival: festival)
              : Image.network(
                  image.src,
                  fit: poster ? BoxFit.contain : BoxFit.cover,
                  semanticLabel: image.alt,
                  // 크롬(웹 빌드)은 사진을 내려받을 때 사진 서버의 허락(CORS 헤더)이 필요한데,
                  // 제주도청 · 제주놀다 포스터 서버는 이 헤더를 주지 않습니다. 그럴 때는 브라우저의 <img> 로 대신 보여 줍니다.
                  // (안드로이드 · iOS 에는 이 제한이 없어 상관없습니다)
                  webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                  errorBuilder: (_, _, _) => _Fallback(festival: festival),
                ),
        ),
      ),
    );
  }
}

/// 사진 출처 한 줄: "포스터 제주특별자치도 · 공공데이터" / "사진 Wikimedia Commons · CC0" (출처를 누르면 원본 쪽으로)
class PhotoCredit extends StatelessWidget {
  const PhotoCredit({super.key, required this.festival});
  final Festival festival;

  @override
  Widget build(BuildContext context) {
    final image = festival.image!;
    const style = TextStyle(fontSize: 11, color: AppColors.muted);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('${isPoster(festival) ? '포스터' : '사진'} ', style: style),
        image.page == null
            ? Text(photoSource(image), style: style)
            : LinkText(photoSource(image), onTap: () => openLink(context, image.page!), style: style),
        Text(' · ${image.license}', style: style),
      ],
    );
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({required this.festival});
  final Festival festival;

  @override
  Widget build(BuildContext context) {
    final tags = festival.tags;
    // 웹과 같은 색 조합: 전시 = 모래 + 틸, 팝업 = 틸 + 감귤, 바다 = 틸, 공연 = 차콜 바탕 + 주황, 그 밖 = 오렌지 · 모래
    final (Color from, Color to, Color fg) = tags.contains('전시')
        ? (AppColors.sky, AppColors.secondary.withValues(alpha: 0.25), AppColors.secondary)
        : tags.contains('팝업')
        ? (AppColors.secondary.withValues(alpha: 0.35), AppColors.primary.withValues(alpha: 0.2), AppColors.secondary)
        : tags.contains('바다')
        ? (
            AppColors.secondary.withValues(alpha: 0.25),
            AppColors.secondary.withValues(alpha: 0.05),
            AppColors.secondary,
          )
        : tags.contains('공연')
        ? (AppColors.ink.withValues(alpha: 0.8), AppColors.primary.withValues(alpha: 0.6), AppColors.sky)
        : (AppColors.primary.withValues(alpha: 0.25), AppColors.sky, AppColors.primary);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [from, to]),
      ),
      child: Center(child: Icon(festivalIcon(festival.icon), size: 44, color: fg)),
    );
  }
}
