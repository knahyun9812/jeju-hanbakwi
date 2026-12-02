import 'package:flutter/material.dart';

import '../brand.dart';
import '../logic/festivals.dart';
import '../logic/info_sites.dart';
import '../models/festival.dart';
import '../theme.dart';
import 'open_link.dart';

/// "더 많은 축제 · 행사 · 전시 정보" — 공식 사이트로 가는 링크 카드(바깥 브라우저로 열림).
/// 첫 화면 아래쪽(목록 · 특산품 다음)에 둡니다. (웹 components/InfoSiteLinks.tsx)
class InfoSiteLinks extends StatelessWidget {
  const InfoSiteLinks({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(FestivalText.infoHeading, style: TextStyle(fontWeight: FontWeight.w700)),
        const Text(FestivalText.infoHint, style: TextStyle(fontSize: 14, color: AppColors.muted)),
        const SizedBox(height: 12),
        for (final site in infoSites)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: InkWell(
                onTap: () => openLink(context, site.url),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(site.owner, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.secondary)),
                      Row(children: [
                        Flexible(child: Text(site.name, style: const TextStyle(fontWeight: FontWeight.w700))),
                        const SizedBox(width: 4),
                        const Icon(Icons.open_in_new, size: 14, color: AppColors.muted, semanticLabel: '바깥 브라우저에서 열림'),
                      ]),
                      Text(site.summary, style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// "축제에서 만나는 특산품" 가로 줄. 특산품 이름 · 제철 · 어느 축제에서 만나는지. (웹 components/SpecialtyRow.tsx)
class SpecialtyRow extends StatelessWidget {
  const SpecialtyRow({super.key, required this.festivals});
  final List<Festival> festivals;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final item in specialties)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: SizedBox(
                width: 224,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                          child: const Icon(Icons.card_giftcard, size: 18, color: AppColors.primary),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                              Text('제철 ${item.season}', style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                              // 그 축제를 서버에서 받았을 때만 이름을 붙입니다.
                              for (final f in festivals.where((f) => f.id == item.festivalId).take(1))
                                Text(f.name,
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.secondary)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
