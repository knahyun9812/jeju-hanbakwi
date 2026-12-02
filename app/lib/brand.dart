// 서비스 이름과 화면 문구를 한 곳에 모았습니다(웹 web/src/lib/brand.ts 와 같은 글).
// 브랜드나 문구를 바꾸려면 여기만 고치세요.

class Brand {
  static const name = '제주 한 바퀴';
  static const tagline = '나만의 제주 여행 길잡이';
  static const description = '전시 · 팝업 · 축제 · 공연을 지도에서 한눈에 찾아보세요.';
  static const greeting = '제주에서 문화생활, 어디서 시작할까요?';
  // 웹의 검색창은 아직 아무 데도 가지 않지만, 앱에서는 검색어를 들고 문화생활 탭으로 갑니다.
  static const searchHint = '전시 · 공연 · 축제 이름을 검색해 보세요';
}

/// 제주 문화생활(전시 · 팝업 · 축제 · 공연) 화면 문구
class FestivalText {
  static const nav = '문화생활';
  // 표지: 큰 영문 제목 + 한 줄. 잡지 표지처럼 짧게 둡니다(웹 brand.ts 와 같음).
  static const coverTitle = 'JEJU MOMENT';
  static const coverSubtitle = '제주에서 보내는 특별한 순간';
  static const description = '전시와 공연, 영화와 축제, 체험과 숲, 제주의 옛이야기까지. 지금 제주에서 열리는 문화생활을 아홉 갈래로 모았어요.';
  static const indexHeading = '목차';

  /// 목록 제목: 분류("전시" 등)와 달 · 날짜를 고르면 그에 맞게
  static String listTitle(String? category, int? month, String? when) {
    final what = category ?? '문화생활';
    if (when != null) return '$when에 열리는 $what';
    if (month != null) return '$month월에 열리는 $what';
    // 문화공간(서점 · 도서관)은 "곧 열리는" 것이 아니라 늘 운영하는 곳이라 따로 씁니다
    return what == '문화공간' ? '언제든 들를 수 있는 문화공간' : '곧 열리는 $what부터';
  }

  static const empty = '조건에 맞는 행사가 없어요. 조건을 줄여 보세요.';
  static const specialtyHeading = '축제에서 만나는 특산품';
  static const mapHeading = '제주 문화생활 지도';
  static const mapHint = '핀을 누르면 이름과 기간이 보여요';
  static const mapNotice =
      '축제 핀은 공공데이터의 개최지 좌표, 전시 · 공연은 공연장 · 미술관마다 핀 하나, 팝업 핀은 화면 확인용 샘플 위치입니다. 끝난 행사는 지도에서 빠집니다. 문화공간(서점 · 도서관 …)은 지도 대신 목록에서 볼 수 있어요. 크게 확대하면 동 경계와 이름이 보여요.';
  // 경계 자료는 CC BY 4.0 이라 출처를 꼭 적어야 합니다(web/scripts/jeju_regions.py).
  static const mapSource = '읍면동 경계: 통계청 SGIS(공공누리 제1유형) · 가공 vuski/admdongkor(CC BY 4.0)';
  static const mapSourceUrl = 'https://github.com/vuski/admdongkor';
  static const kindHeading = '분야별로 보기';
  /// 그 분야에 모은 행사가 아직 하나도 없을 때(문화공간 등)
  static String genreNone(String label) => '아직 모아 둔 「$label」 소식이 없어요. 새 소식이 생기면 여기에 채워 둘게요.';
  static String kindEmpty(String label) => '지금 열려 있거나 곧 열리는 $label이(가) 없어요.';
  static const loading = '문화생활 정보를 불러오는 중이에요...';
  static const loadError = '문화생활 정보를 불러오지 못했어요.\n서버(api)가 켜져 있는지 확인한 뒤 다시 불러와 주세요.';
  static const infoHeading = '더 많은 축제 · 행사 · 전시 정보';
  static const infoHint = '날짜가 자주 바뀌니 최신 정보는 공식 사이트에서 확인하세요.';
  static const promoTitle = '이번 달엔 어떤 전시 · 공연 · 축제가 열릴까?';
  static const promoBody = '공공데이터로 모은 제주 전시 · 공연과 계절 축제를 달별로 살펴보세요.';
  static const notice =
      '축제는 공공데이터포털 전국문화축제표준데이터(2026년 개최 기록), 전시 · 공연은 제주특별자치도 OpenAPI(제주문화예술진흥원 · 제주돌문화공원 · 전시문화행사정보)에서 가져왔습니다. 팝업은 공공데이터에 없어 이름에 「(샘플)」이 붙은 지어낸 자료입니다. 일정은 바뀔 수 있으니 가기 전에 공식 안내를 확인하세요.';
}

/// 문화생활 상세 화면 문구
class DetailText {
  static const infoHeading = '공식 정보';
  static const officialLink = '공식 안내 보기';
  static const tipsHeading = '알아 두면 좋은 꿀팁';
  static const tipsNote = '공식 데이터(기간 · 요금 · 같은 장소의 다른 행사)로 정리했어요.';
  static const aiHeading = 'AI 꿀팁';
  static const aiNote = 'AI가 위 공식 정보만 보고 만든 참고용 팁이에요. 방문 후기가 아니니 중요한 내용은 공식 안내로 확인하세요.';
  static const aiLoading = 'AI가 꿀팁을 정리하는 중이에요...';
  static const aiUnavailable = 'AI 꿀팁을 아직 준비하지 못했어요. 잠시 뒤 다시 열어 보세요.';
  static const venueHeading = '장소 안내';
  static const venueNote = '공식 누리집에서 확인한 내용이에요.';
  static const venueLink = '찾아오시는 길';
  static const mapLink = '지도에서 보기';
  static const notFound = '찾는 행사가 없어요. 이미 끝나서 지워졌을 수 있어요.';
  static const loading = '행사 정보를 불러오는 중이에요...';
}

/// 언제 갈까 · 날씨 문구
class WhenText {
  static const label = '언제 갈까요';
  static const any = '언제든';
  static const today = '오늘';
  static const weekend = '이번 주말';
  static const pickDate = '날짜 고르기';
  static const indoorOnly = '실내만 보기';
  static const festivalNote = '축제는 공공데이터의 올해 개최 기간으로 예상한 날짜예요.';
  static String rain(String day, String area, int prob) => '$day $area에 비 소식이 있어요(강수 확률 $prob%). 실내 전시 · 공연은 어때요?';
  static const rainButton = '실내만 보기';
  static const homeRain = '오늘 제주에 비 소식이 있어요. 실내 전시 · 공연을 골라 봤어요.';
  static const homeRainLink = '오늘 열린 실내 행사 보기';
  static const homeWeekendLink = '이번 주말 문화생활 보기';
}

/// 홈 지도 "내 위치" 문구(웹 brand.ts 의 LOCATION_TEXT 와 같음)
class LocationText {
  static const near = '내 위치 주변을 보여 드려요';
  static const outside = '지금은 제주 밖에 계셔서 제주 전체를 보여 드려요';
  static const denied = '위치 권한이 없어 제주 전체를 보여 드려요';
  static const unavailable = '위치를 찾지 못해 제주 전체를 보여 드려요';
  static const meButton = '내 위치';
  static const allButton = '제주 전체';
}
