// 나만의 리스트(즐겨찾기) 계산. 웹 web/src/lib/favorites.ts 와 같은 규칙입니다.
// 저장(이 휴대폰)은 controllers/favorites_controller.dart 가 하고, 여기는 화면 없이 테스트할 수 있는 순수 함수만 둡니다.
import '../models/festival.dart';

/// 저장할 때 쓰는 이름(웹 localStorage 와 같은 이름)
const favoritesKey = 'jeju-moment:favorites';

/// 하트 누르기: 담겨 있으면 빼고, 아니면 맨 앞에 담습니다(최근에 담은 것이 위).
List<String> toggleFavorite(List<String> ids, String id) => ids.contains(id)
    ? [
        for (final x in ids)
          if (x != id) x,
      ]
    : [id, ...ids];

/// 담은 순서대로 행사 찾기. 서버 목록에 없는 id(끝나서 빠진 것)는 건너뜁니다.
List<Festival> pickFavorites(List<Festival> festivals, List<String> ids) {
  final byId = {for (final f in festivals) f.id: f};
  return [
    for (final id in ids)
      if (byId[id] != null) byId[id]!,
  ];
}
