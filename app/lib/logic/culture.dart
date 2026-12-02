// 첫 화면 "분야별로 보기"(아홉 칸 숫자)와 지도 범례에 쓰는 계산. (웹 web/src/lib/culture.ts)
import '../models/festival.dart';
import 'festivals.dart';

/// 칸마다 개수(끝난 것 · 먼 스포츠는 빼고). 버튼 아래 숫자와 "전체 보기 n곳"에 씁니다.
Map<FestivalGenre, int> countByGenre(List<Festival> festivals, String today) {
  final counts = {for (final genre in FestivalGenre.values) genre: 0};
  for (final f in festivals) {
    if (!isEnded(f, today) && isShownNow(f, today)) counts[f.genre] = counts[f.genre]! + 1;
  }
  return counts;
}

/// 지도 범례의 핀 모양별 개수: 해마다 열리는 것(동그라미) · 날짜가 정해진 것(둥근 네모). 끝난 것은 뺍니다.
({int yearly, int dated}) countPinShapes(List<Festival> festivals, String today) {
  final shown =
      festivals.where((f) => f.kind != FestivalKind.space && !isEnded(f, today) && isShownNow(f, today)).toList();
  final dated = shown.where(isDated).length;
  return (yearly: shown.length - dated, dated: dated);
}
