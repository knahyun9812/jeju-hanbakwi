import 'package:flutter/foundation.dart';

import '../app_scope.dart';
import '../logic/culture.dart';
import '../logic/festivals.dart';
import '../logic/when.dart';
import '../models/festival.dart';
import 'culture_store.dart';

/// 문화생활 목록 화면의 상태(분류 · 지역 · 검색어 · 달 · 언제 · 실내만). 웹 hooks/useFestivalExplorer 와 같은 일.
/// 자료는 [CultureStore] 가 서버에서 받아 둔 것을 쓰고, 여기서는 고른 조건만 들고 있습니다.
class FestivalExplorer extends ChangeNotifier {
  FestivalExplorer({required this.store});

  final CultureStore store;
  FestivalFilter filter = const FestivalFilter();

  String get today => store.today;

  /// 지금 거르는 조건에 맞는 분류 칸 이름(없으면 "전체")
  String get category =>
      festivalCategories.where((c) => c.genre == filter.genre && c.tag == filter.tag).firstOrNull?.label ?? '전체';

  /// 고른 "언제"의 날짜들(언제든이면 null) · 목록 제목에 붙일 말
  List<String>? get days => daysFor(filter.when, today);
  String? get whenText => whenLabel(filter.when, today);

  /// 목차의 칸마다 개수(끝난 것 빼고)
  Map<FestivalGenre, int> get genreCounts => countByGenre(store.festivals, today);

  /// 조건에 맞는 것(곧 열리는 순)
  List<Festival> get festivals => filterFestivals(store.festivals, filter, today);

  void _set(FestivalFilter next) {
    filter = next;
    notifyListeners();
  }

  /// 상세에서 보낸 요청(분야 · 언제 · 실내만 · 검색어)으로 처음부터 다시 거릅니다(웹의 주소 ?genre=…).
  void apply(FestivalsRequest request) => _set(FestivalFilter(
        genre: request.genre,
        when: request.when,
        indoorOnly: request.indoorOnly,
        keyword: request.keyword,
      ));

  void setCategory(String label) {
    final c = festivalCategories.firstWhere((c) => c.label == label, orElse: () => festivalCategories.first);
    _set(filter.copyWith(genre: () => c.genre, tag: () => c.tag));
  }

  void setRegion(String region) => _set(filter.copyWith(region: region));
  void setKeyword(String keyword) => _set(filter.copyWith(keyword: keyword));

  // 달과 날짜는 함께 고를 수 없어서, 하나를 고르면 다른 하나를 비웁니다.
  void setMonth(int? month) => _set(filter.copyWith(month: () => month, when: month == null ? null : () => null));
  void setWhen(When when) => _set(filter.copyWith(when: () => when, month: when == null ? null : () => null));
  void setIndoorOnly(bool on) => _set(filter.copyWith(indoorOnly: on));
  void reset() => _set(const FestivalFilter());
}
