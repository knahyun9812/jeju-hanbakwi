// 제주 문화생활 화면에 쓰는 계산 함수(화면 없이 테스트하는 순수 함수).
// 웹 web/src/lib/festivals.ts 와 같은 규칙 · 같은 결과를 냅니다.
//
// 축제와 나머지의 차이: 축제는 해마다 비슷한 때 다시 열리므로 "달(months)"로 셉니다.
// 팝업 · 전시 · 공연은 한 번 정해진 날짜에 열리므로 "기간(dates)"으로 세고, 끝나면 목록 · 지도에서 숨깁니다.
import 'dart:math' as math;

import '../models/festival.dart';
import 'when.dart';

/// 분야 이름(화면 글). 홈의 다섯 버튼 · 분류 줄 · 카드 표시가 함께 씁니다. 순서 = 버튼 순서.
const kindLabels = <FestivalKind, String>{
  FestivalKind.exhibition: '전시',
  FestivalKind.popup: '팝업',
  FestivalKind.festival: '축제',
  FestivalKind.performance: '공연',
  FestivalKind.sport: '스포츠',
};

String kindLabel(FestivalKind kind) => kindLabels[kind] ?? '';

/// 스포츠는 가까운 것만 보여 줍니다: 이번 달부터 이 달 수 안에 열리는 것(너무 먼 일정은 숨김)
const sportWindowMonths = 2;

/// 위쪽 분류 줄. 앞쪽은 분야(kind), 뒤쪽은 축제의 성격(tag)으로 거릅니다. 둘 다 null 이면 "전체".
class FestivalCategory {
  final String label;
  final FestivalKind? kind;
  final String? tag;
  const FestivalCategory(this.label, {this.kind, this.tag});
}

final festivalCategories = <FestivalCategory>[
  const FestivalCategory('전체'),
  for (final e in kindLabels.entries) FestivalCategory(e.value, kind: e.key),
  const FestivalCategory('꽃 축제', tag: '꽃'),
  const FestivalCategory('바다', tag: '바다'),
  const FestivalCategory('먹거리', tag: '먹거리'),
  const FestivalCategory('전통문화', tag: '전통문화'),
  const FestivalCategory('특산품', tag: '특산품'),
];

const festivalRegions = ['전체', '제주시', '서귀포시'];

/// 특산품 줄. festivalId 로 서버에서 받은 축제와 이어 붙입니다(그 축제가 없으면 이름만 보임).
class Specialty {
  final String name;
  final String season;
  final String festivalId;
  const Specialty(this.name, this.season, this.festivalId);
}

const specialties = [
  Specialty('부시리', '1 ~ 2월', 'busiri'),
  Specialty('고사리', '4 ~ 5월', 'gosari'),
  Specialty('청보리', '4 ~ 5월', 'gapado'),
  Specialty('자리돔', '5 ~ 6월', 'bomok-jaridom'),
  Specialty('메밀', '6월 · 10월', 'memil'),
  Specialty('감귤', '11 ~ 2월', 'hyodon-citrus-blossom'),
];

/// "2026-11-30" → 11
int monthOf(String date) => int.parse(date.substring(5, 7));

/// "2026-12-05" → "12.5"
String shortDate(String date) => '${int.parse(date.substring(5, 7))}.${int.parse(date.substring(8, 10))}';

/// 공공데이터가 준 행사 포스터인지(세로 포스터라 자르지 않고 통째로 보여 줌).
bool isPoster(Festival f) =>
    (f.kind == FestivalKind.exhibition || f.kind == FestivalKind.performance) && f.image?.license == '공공데이터';

/// 사진 출처 이름: Wikimedia 사진이면 "Wikimedia Commons", 그 밖(공공데이터 포스터)은 "제주특별자치도"
String photoSource(FestivalImage image) =>
    (image.page ?? '').contains('wikimedia.org') ? 'Wikimedia Commons' : '제주특별자치도';

/// 날짜가 정해진 것(팝업 · 전시 · 공연)인지
bool isDated(Festival f) => f.dates != null;

/// 이미 끝났는지(축제는 해마다 열리므로 끝나지 않음)
bool isEnded(Festival f, String today) => f.dates != null && f.dates!.end.compareTo(today) < 0;

/// 오늘 열려 있는지(날짜가 정해진 것만)
bool isOpenToday(Festival f, String today) =>
    f.dates != null && f.dates!.start.compareTo(today) <= 0 && today.compareTo(f.dates!.end) <= 0;

/// 이번 달부터 몇 달 뒤에 열리는지(0 = 이번 달). 12월 → 1월은 1달 뒤로 셉니다.
int monthsUntil(Festival f, int month) => f.months.map((m) => (m - month + 12) % 12).reduce(math.min);

/// 그 달에 열리는지
bool isHeldIn(Festival f, int month) => f.months.contains(month);

/// 지금 보여 줄 스포츠인지(스포츠가 아니면 늘 true)
bool isShownNow(Festival f, String today) =>
    f.kind != FestivalKind.sport || monthsUntil(f, monthOf(today)) <= sportWindowMonths;

/// 열리는 달을 사람이 읽는 글로: [12, 1] → "12 ~ 1월", [10] → "10월"
String monthsLabel(Festival f) => f.months.length == 1 ? '${f.months.first}월' : '${f.months.first} ~ ${f.months.last}월';

/// 카드 · 지도에 쓰는 기간 글: 팝업 "12.5 ~ 12.25", 하루 공연 "12.5", 축제 "3 ~ 4월"
String periodLabel(Festival f) {
  final dates = f.dates;
  if (dates == null) return monthsLabel(f);
  return dates.start == dates.end ? shortDate(dates.start) : '${shortDate(dates.start)} ~ ${shortDate(dates.end)}';
}

/// 축제의 공공데이터 개최 기록: "2026년 4.4 ~ 4.5 열림". 기록이 없으면 null.
String? lastHeldLabel(Festival f) {
  final held = f.lastHeld;
  if (held == null) return null;
  final range = held.start == held.end ? shortDate(held.start) : '${shortDate(held.start)} ~ ${shortDate(held.end)}';
  return '${held.start.substring(0, 4)}년 $range 열림';
}

/// 카드 위 작은 표시. 팝업은 날짜로, 축제는 달로 셉니다. 알릴 것이 없으면 null.
String? cardBadge(Festival f, String today) {
  final left = monthsUntil(f, monthOf(today));
  if (f.dates != null) {
    if (isOpenToday(f, today)) return '지금 열려 있어요';
    if (left <= 1) return '${shortDate(f.dates!.start)} 시작';
    return '기간 한정';
  }
  if (left == 0) return '이번 달 열려요';
  if (left == 1) return '다음 달 열려요';
  return null;
}

/// 목록 화면의 거르는 조건
class FestivalFilter {
  final FestivalKind? kind; // null = 모든 분야
  final String? tag;
  final String region; // 전체 · 제주시 · 서귀포시
  final String keyword;
  final int? month; // null = 모든 달
  final When when; // today · weekend · "2026-12-05", null = 언제든
  final bool indoorOnly;

  const FestivalFilter({
    this.kind,
    this.tag,
    this.region = '전체',
    this.keyword = '',
    this.month,
    this.when,
    this.indoorOnly = false,
  });

  /// 바꾼 값만 새로. null 로 비우는 칸(kind · tag · month · when)은 함수로 넘깁니다: copyWith(month: () => null)
  FestivalFilter copyWith({
    FestivalKind? Function()? kind,
    String? Function()? tag,
    String? region,
    String? keyword,
    int? Function()? month,
    When Function()? when,
    bool? indoorOnly,
  }) =>
      FestivalFilter(
        kind: kind == null ? this.kind : kind(),
        tag: tag == null ? this.tag : tag(),
        region: region ?? this.region,
        keyword: keyword ?? this.keyword,
        month: month == null ? this.month : month(),
        when: when == null ? this.when : when(),
        indoorOnly: indoorOnly ?? this.indoorOnly,
      );
}

/// 끝난 것을 빼고, 분류 · 지역 · 검색어(이름, 장소, 즐길 거리) · 달 · 날짜 · 실내로 거른 뒤
/// 이번 달에 가까운 순(곧 열리는 것 먼저)으로 줄 세웁니다.
List<Festival> filterFestivals(List<Festival> festivals, FestivalFilter filter, String today) {
  final keyword = filter.keyword.trim();
  final currentMonth = monthOf(today);
  final days = daysFor(filter.when, today);
  final result = festivals.where((f) {
    if (isEnded(f, today)) return false;
    if (!isShownNow(f, today)) return false; // 먼 스포츠 일정은 숨김
    if (filter.kind != null && f.kind != filter.kind) return false;
    if (filter.tag != null && !f.tags.contains(filter.tag)) return false;
    if (filter.region != '전체' && f.region != filter.region) return false;
    if (filter.month != null && !isHeldIn(f, filter.month!)) return false;
    if (days != null && !days.any((day) => isOnDay(f, day))) return false;
    if (filter.indoorOnly && f.indoor != true) return false;
    if (keyword.isNotEmpty && ![f.name, f.place, ...f.highlights].join(' ').contains(keyword)) return false;
    return true;
  }).toList();
  // 같은 달이면 날짜가 있는 것끼리는 먼저 시작하는 것부터. List.sort 는 같은 값의 순서를 지키지 않을 수 있어
  // 원래 순서(서버의 시작 날짜 순)를 마지막 기준으로 둡니다.
  final order = {for (var i = 0; i < result.length; i++) result[i].id: i};
  result.sort((a, b) {
    final byMonth = monthsUntil(a, currentMonth) - monthsUntil(b, currentMonth);
    if (byMonth != 0) return byMonth;
    if (a.dates != null && b.dates != null) {
      final byStart = a.dates!.start.compareTo(b.dates!.start);
      if (byStart != 0) return byStart;
    }
    return order[a.id]! - order[b.id]!;
  });
  return result;
}
