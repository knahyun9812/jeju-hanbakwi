// 서비스 이름과 화면 문구를 한 곳에 모았습니다(웹 web/src/lib/brand.ts 와 같은 글).
// 브랜드나 문구를 바꾸려면 여기만 고치세요.

class Brand {
  // 로고(첫 화면 맨 위) · 앱 제목. 영문 이름은 여기 한 곳에만 둡니다(표지는 한글 제목). 웹 brand.ts 와 같음.
  static const name = 'JEJU MOMENT';
  static const tagline = '제주에서 보내는 특별한 순간';
  static const description = '전시 · 공연 · 축제 · 팝업 · 문화공간을 지도에서 한눈에 찾아보세요.';
}

/// 아래 탭(앱) · 위쪽 메뉴(웹) 세 곳(웹 brand.ts 의 NAV_ITEMS 와 같은 이름)
class NavText {
  static const home = '홈';
  static const culture = '문화생활';
  static const myList = '나만의 리스트';
}

/// 문화생활 탭(분야별 카드 넘겨보기) 문구(웹 CULTURE_TEXT)
class CultureText {
  static const title = '문화생활';
  static const hint = '분야를 고르고 카드를 옆으로 넘겨 보세요. 카드를 누르면 자세히 볼 수 있어요.';
  static String deckTitle(String label) => label == '문화공간' ? '언제든 들를 수 있는 문화공간' : '곧 열리는 $label';
  static const detail = '자세히 보기';
}

/// 나만의 리스트 탭 · 하트 버튼 문구(웹 MY_LIST_TEXT. 저장 위치만 "휴대폰"으로)
class MyListText {
  static const title = '나만의 리스트';
  static const hint = '하트를 누른 문화생활이 여기에 담겨요. 이 휴대폰에만 저장돼요.';
  static const count = '담은 곳';
  // 담은 곳만 핀으로 꽂은 지도: 목록만으로는 어디에 있는지 한눈에 알기 어려워서(웹 brand.ts 와 같음)
  static const mapHeading = '담은 곳 지도';
  static const mapHint = '내가 하트를 누른 곳만 핀으로 보여요. 핀을 누르면 이름과 기간이 보여요.';
  static const empty = '아직 담은 곳이 없어요. 카드의 하트를 눌러 담아 보세요.';
  static const browse = '문화생활 둘러보기';
  static const add = '나만의 리스트에 담기';
  static const remove = '나만의 리스트에서 빼기';
  static const saved = '담았어요';
  static String gone(int n) => '끝나서 목록에서 빠진 $n곳은 보이지 않아요.';
}

/// 제주 문화생활(전시 · 팝업 · 축제 · 공연) 화면 문구
class FestivalText {
  // 표지: 큰 한글 제목(줄마다 끊어 둠) + 한 줄 소개. 잡지 표지처럼 짧게 둡니다(웹 brand.ts 와 같음).
  static const coverLines = ['제주에서 보내는', '특별한 순간'];
  // 문화생활은 늘 일상에 있다는 뜻으로, 도민의 일상과 여행자의 여행을 함께 담았습니다(줄마다 끊어 둠).
  static const descriptionLines = ['매일의 일상에도, 한 번의 여행에도.', '제주에서의 문화생활을 가까이 만나 보세요.'];

  static const mapHeading = '제주 문화생활 지도';
  static const mapHint = '핀을 누르면 이름과 기간이 보여요';

  /// 핀 크기 · 흐림 설명(색은 분야라서 시기는 크기로 알려 줌)
  static const mapSizeHint = '큰 핀 = 이번 달 · 흐린 핀 = 두 달 뒤부터';
  static const mapNotice =
      '축제 핀은 공공데이터의 개최지 좌표, 전시 · 공연은 공연장 · 미술관마다 핀 하나, 팝업 핀은 화면 확인용 샘플 위치입니다. 끝난 행사는 지도에서 빠집니다. 핀 색은 분야, 크기는 시기예요. 문화공간(서점 · 도서관 …)은 늘 열려 있어 갈색 핀으로 보여요. 크게 확대하면 동 경계와 이름이 보여요.';
  // 경계 자료는 CC BY 4.0 이라 출처를 꼭 적어야 합니다(web/scripts/jeju_regions.py).
  static const mapSource = '읍면동 경계: 통계청 SGIS(공공누리 제1유형) · 가공 vuski/admdongkor(CC BY 4.0)';
  static const mapSourceUrl = 'https://github.com/vuski/admdongkor';
  static const kindHeading = '분야별로 보기';

  /// 그 분야에 모은 행사가 아직 하나도 없을 때(문화공간 등)
  static String genreNone(String label) => '아직 모아 둔 「$label」 소식이 없어요. 새 소식이 생기면 여기에 채워 둘게요.';
  static const loading = '문화생활 정보를 불러오는 중이에요...';
  static const loadError = '문화생활 정보를 불러오지 못했어요.\n서버(api)가 켜져 있는지 확인한 뒤 다시 불러와 주세요.';

  /// 홈 3 × 3 아래 버튼: 고른 분야가 있으면 그 분야 카드로
  static String deckLink(String? label) => label != null ? '「$label」 카드 넘겨보기' : '문화생활 카드 넘겨보기';
  static const notice =
      '축제는 공공데이터포털 전국문화축제표준데이터(2026년 개최 기록), 전시 · 공연은 제주특별자치도 OpenAPI(제주문화예술진흥원 · 제주돌문화공원 · 전시문화행사정보)에서 가져왔습니다. 팝업은 공공데이터에 없어 이름에 「(샘플)」이 붙은 지어낸 자료입니다. 일정은 바뀔 수 있으니 가기 전에 공식 안내를 확인하세요.';
}

/// 문화생활 상세 화면 문구
class DetailText {
  static const back = '← 처음 화면으로';

  /// "← 전시·예술 카드": 문화생활 탭의 그 분야 카드 묶음으로
  static const backToDeck = '카드';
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
