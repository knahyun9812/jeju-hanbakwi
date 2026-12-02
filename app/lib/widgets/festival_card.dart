import 'package:flutter/material.dart';

import '../logic/festivals.dart';
import '../models/festival.dart';
import '../theme.dart';
import 'festival_photo.dart';
import 'open_link.dart';

/// 문화생활 카드: 사진 → 이름 · 기간 → 장소 → 한 줄 소개 → 즐길 거리(전시 · 공연은 관람 안내) → 개최 기록 · 공식 안내 · 사진 출처.
/// 웹 components/FestivalCard.tsx 와 같은 순서입니다. 사진 · 이름을 누르면 [onOpen](상세 화면)으로 갑니다.
class FestivalCard extends StatelessWidget {
  const FestivalCard({super.key, required this.festival, required this.today, required this.onOpen});
  final Festival festival;
  final String today;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final f = festival;
    final note = cardBadge(f, today);
    final held = lastHeldLabel(f);
    final showKind = isDated(f) || f.kind == FestivalKind.sport || f.kind == FestivalKind.space;
    const small = TextStyle(fontSize: 12, color: AppColors.muted);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: onOpen,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Stack(
            children: [
              FestivalPhoto(festival: f),
              if (note != null) Positioned(left: 12, top: 12, child: _Badge(note)),
              // 팝업 · 전시 · 공연 · 스포츠는 해마다 열리는 축제와 다르다는 것을 한눈에 보이게 오른쪽 위에 분야를 표시합니다.
              if (showKind) Positioned(right: 12, top: 12, child: _Badge(kindLabel(f.kind), dark: true)),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: onOpen,
                child: Text(f.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
            const SizedBox(width: 8),
            Text(periodLabel(f),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.secondary)),
          ],
        ),
        const SizedBox(height: 2),
        Text('${f.region} · ${f.place}', style: const TextStyle(fontSize: 14, color: AppColors.muted)),
        if (f.summary.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(f.summary, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14)),
        ],
        if (f.highlights.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text.rich(
            TextSpan(children: [
              // 전시 · 공연의 highlights 는 시간 · 요금이라 "관람 안내"로 부릅니다.
              TextSpan(
                text: f.kind == FestivalKind.exhibition || f.kind == FestivalKind.performance
                    ? '관람 안내 '
                    : (f.kind == FestivalKind.space ? '이용 안내 ' : '즐길 거리 '),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              TextSpan(text: f.highlights.join(' · '), style: const TextStyle(color: AppColors.muted)),
            ]),
            style: const TextStyle(fontSize: 14),
          ),
        ],
        if (held != null || f.homepage != null)
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (held != null) Text('$held (공공데이터)', style: small),
              if (held != null && f.homepage != null) const Text(' · ', style: small),
              if (f.homepage != null)
                LinkText('공식 안내',
                    onTap: () => openLink(context, f.homepage!),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.secondary)),
            ],
          ),
        if (f.image != null) PhotoCredit(festival: f),
      ],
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

class _Badge extends StatelessWidget {
  const _Badge(this.text, {this.dark = false});
  final String text;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: dark ? AppColors.ink : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 2, offset: Offset(0, 1))],
      ),
      child: Text(text,
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: dark ? Colors.white : AppColors.ink)),
    );
  }
}
