// 서비스 이름과 화면 문구를 한 곳에 모았습니다(웹 web/src/lib/brand.ts 와 같은 글).
// 브랜드나 문구를 바꾸려면 여기만 고치세요.

import 'models/festival.dart';

class Brand {
  // 로고(첫 화면 맨 위) · 앱 제목. 영문 이름은 여기 한 곳에만 둡니다(표지는 한글 제목). 웹 brand.ts 와 같음.
  static const name = 'JEJU MOMENT';
  static const tagline = '제주에서 보내는 특별한 순간';
  static const description = '전시 · 공연 · 축제 · 팝업 · 문화공간을 지도에서 한눈에 찾아보세요.';
}

/// 아래 탭(앱) · 위쪽 메뉴(웹) 네 곳(웹 brand.ts 의 NAV_ITEMS 와 같은 이름)
class NavText {
  static const home = '홈';
  static const culture = '문화생활';
  static const special = '특별한 제주';
  static const myList = '나만의 리스트';
}

/// 특별한 제주 탭 · 상세 문구(웹 SPECIAL_TEXT 와 같은 글)
class SpecialText {
  static const title = '특별한 제주';
  static const hint = '오일장 · 오름 · 해수욕장 · 올레길 · 향토음식 · 신화와 박물관. 언제 가도 그 자리에 있는 제주를 모았어요.';

  /// 맨 위 칩 여섯 칸 이름(순서는 models/local_place.dart 의 LocalSection)
  static const sections = {
    'market': '오일장',
    'oreum': '오름',
    'beach': '해수욕장',
    'olle': '올레길',
    'food': '향토음식',
    'myth': '신화와 박물관',
  };
  static const mapHint = '핀을 누르면 이름이 보여요';
  static const all = '전체';
  static String count(int n) => '$n곳';
  static const empty = '조건에 맞는 곳이 없어요. 거르개를 「전체」로 바꿔 보세요.';
  static const loading = '특별한 제주를 불러오는 중이에요...';
  static const loadError = '특별한 제주를 불러오지 못했어요.';
  // 오일장
  static String marketToday(List<String> names) => '오늘 열리는 장 ${names.length}곳 · ${names.join(' · ')}';
  static const marketNone = '오늘은 열리는 오일장이 없어요. 카드에서 다음 장날을 확인하세요.';
  static const marketDays = '장날';
  static const filterLabel = '거르기';
  static const beachSeason = '지금은 해수욕 철이에요. 해수욕장은 보통 7~8월에 열고, 올해 일정은 제주도 공고로 확인하세요.';
  static const beachNote = '해수욕장은 보통 7~8월에 열어요. 개장 기간은 해마다 공고로 바뀌어요. 붐빔 정도는 지난해 이용객 수로 나눴어요.';
  static const olleNote = '지도 핀은 코스 출발점이에요. 추자도 코스(18-1 · 18-2)는 본섬 북쪽 먼 바다라 지도 밖에 있어요.';
  static const oreumNote = '자연휴식년으로 출입을 막는 오름이 해마다 바뀌어요. 가기 전에 제주도 안내를 확인하세요.';
  static const marketNote = '날짜 끝자리로 서는 장이에요(2 · 7일장 → 2 · 7 · 12 · 17 · 22 · 27일). 설 · 추석에는 쉬는 장이 있어요.';
  // 상세
  static String back(String section) => '← $section';
  static const infoHeading = '정보';
  static const homepage = '공식 안내 보기';
  static const mapLink = '지도에서 보기';
  static const notFound = '찾는 곳이 없어요. 주소가 바뀌었을 수 있어요.';
  static const detailLoading = '정보를 불러오는 중이에요...';
  static const localHeading = '특별한 제주';
  static const notice =
      '공공데이터포털(전국전통시장표준데이터 · 제주 오름 요약설명 · 서귀포시 이용가능 오름 · 해수욕장현황 · 올레코스현황 · 향토음식업소 지정 현황 · 전국박물관미술관정보표준데이터)에서 모았어요. 운영 정보는 바뀔 수 있으니 가기 전에 확인하세요.';
}

/// 목록 「더 보기」(나눠 받기) 문구 — 문화생활 · 특별한 제주 · 후기가 함께 씀 (웹 brand.ts 의 PAGING_TEXT)
class PagingText {
  static const more = '더 보기';
  static const loadingMore = '더 불러오는 중...';
  static const moreError = '다음 목록을 불러오지 못했어요.';
  static const retry = '다시 시도';
  static String shown(int shown, int total) => '$total개 중 $shown개를 보고 있어요';
}

/// 문화생활 탭(분야별 카드 넘겨보기) 문구(웹 CULTURE_TEXT)
class CultureText {
  static const title = '문화생활';
  static const hint = '분야를 고르고 카드를 옆으로 넘겨 보세요. 카드를 누르면 자세히 볼 수 있어요.';
  static String deckTitle(String label) => label == '문화공간' ? '언제든 들를 수 있는 문화공간' : '곧 열리는 $label';

  /// 상태 칩(웹 CULTURE_TEXT.statuses). 문화공간은 늘 열려 있어 칩을 두지 않습니다.
  static const statuses = {FestivalStatus.now: '진행 중', FestivalStatus.soon: '곧 시작', FestivalStatus.past: '지난'};
  static String statusTitle(FestivalStatus status, String label) => switch (status) {
    FestivalStatus.now => '지금 볼 수 있는 $label',
    FestivalStatus.soon => '곧 시작하는 $label',
    FestivalStatus.past => '지난 $label',
  };
  static String statusNone(FestivalStatus status, String label) => switch (status) {
    FestivalStatus.now => '지금 진행 중인 「$label」이 없어요. 「곧 시작」을 눌러 보세요.',
    FestivalStatus.soon => '곧 시작하는 「$label」이 아직 없어요.',
    FestivalStatus.past => '지난 「$label」 기록이 없어요.',
  };
  static const detail = '자세히 보기';
}

/// 나만의 리스트 탭 · 하트 버튼 문구(웹 MY_LIST_TEXT. 저장 위치만 "휴대폰"으로)
class MyListText {
  static const title = '나만의 리스트';
  static const hint = '하트를 누른 문화생활 · 특별한 제주가 여기에 담겨요. 이 휴대폰에만 저장돼요.';
  static const count = '담은 곳';
  // 담은 곳만 핀으로 꽂은 지도: 목록만으로는 어디에 있는지 한눈에 알기 어려워서(웹 brand.ts 와 같음)
  static const mapHeading = '담은 곳 지도';
  static const mapHint = '내가 하트를 누른 곳만 핀으로 보여요. 핀을 누르면 이름과 기간이 보여요.';
  static const empty = '아직 담은 곳이 없어요. 카드의 하트를 눌러 담아 보세요.';
  static const browse = '문화생활 둘러보기';
  static const add = '나만의 리스트에 담기';
  static const remove = '나만의 리스트에서 빼기';
  static const saved = '담았어요';
  // 담은 곳이 목록에 없는 것은 끝나서가 아니라 관리자가 내렸거나 지운 경우(끝난 곳도 리스트엔 그대로 보임)
  static String gone(int n) => '정보가 내려간 $n곳은 보이지 않아요.';
  // 가고 싶은 곳(하트) · 다녀온 곳(날짜와 함께 기록)을 나눠 봅니다(웹 brand.ts 와 같음).
  static const wishTab = '가고 싶은 곳';
  static const visitedTab = '다녀온 곳';
  static const visitDate = '다녀온 날';
  static const visit = '다녀왔어요';
  static String visitedOn(String day) => '$day에 다녀왔어요';
  static const undo = '되돌리기';
  static const visitedEmpty = "아직 다녀온 곳이 없어요. 가고 싶은 곳에서 날짜를 고르고 '다녀왔어요'를 눌러 보세요.";
  static const visitedMapHeading = '다녀온 곳 지도';
  static const visitedMapHint = '다녀왔어요를 누른 곳만 핀으로 보여요.';
  // 갈 날: 가고 싶은 곳마다 언제 갈지 하나 정해 두면 내 캘린더에 찍혀요(웹 brand.ts 와 같음).
  static const planDate = '갈 날';
  static const planPick = '날짜 고르기';
  static const planClear = '갈 날 지우기';
  // 목록 / 캘린더 전환과 내 캘린더
  static const viewList = '목록';
  static const viewCalendar = '캘린더';
  static const calendarHeading = '내 캘린더';
  static const calendarHint = '가고 싶은 곳의 행사 기간 · 갈 날 · 다녀온 날을 한 달에 모아 봐요. 날짜를 누르면 그날의 곳이 보여요.';
  static String monthTitle(String month) => '${month.substring(0, 4)}년 ${int.parse(month.substring(5, 7))}월';
  static const prevMonth = '이전 달';
  static const nextMonth = '다음 달';
  static const thisMonth = '이번 달';
  static const dayPeriod = '행사 기간';
  static const dayPlan = '갈 날';
  static const dayVisit = '다녀온 날';
  static const dayEmpty = '이날은 찍힌 곳이 없어요.';
  static const pickDay = '날짜를 누르면 그날의 곳이 여기에 보여요.';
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

  /// 3 × 3 옆 「특별한 제주」 탭으로 가는 칸(주황 바탕 · 귤, 웹 FESTIVAL_TEXT.specialTile 과 같음)
  static const specialTile = '특별한 제주';
  static const specialTileAria = '특별한 제주 탭으로 가기';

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

/// 도움말 답 옆 배지: 지금 있어요 · 일부만 · 준비 중(웹 HELP_TEXT.status 와 같은 순서)
enum HelpStatus { ready, partial, soon }

/// 바로 가기: 누르면 그 탭으로(웹은 주소, 앱은 탭 번호 — ShellController 의 homeTab … myTab)
class HelpLink {
  const HelpLink(this.tab, this.label);
  final int tab;
  final String label;
}

class HelpQuestion {
  const HelpQuestion(this.q, this.a, this.status);
  final String q;
  final String a;
  final HelpStatus status;
}

class HelpTopic {
  const HelpTopic({required this.id, required this.title, required this.summary, this.link, required this.questions});
  final String id;
  final String title;
  final String summary;
  final HelpLink? link;
  final List<HelpQuestion> questions;
}

/// 도움말 챗봇 문구(웹 brand.ts 의 HELP_TEXT 와 같은 글). 목차 · 질문 · 답도 여기서 고칩니다.
class HelpText {
  static const open = '도움말 챗봇 열기';
  static const close = '도움말 닫기';
  static const title = '제주 모먼트 도우미';
  static const greeting = '안녕하세요! 궁금한 곳을 골라 주세요. 탭 설명과 자주 묻는 질문을 정리해 두었어요.';
  static const again = '다른 것도 궁금하면 골라 주세요.';
  static const backToTopics = '처음 목차로';
  static const go = '바로 가기';

  // 시트 아래 「AI 자유 질문」(웹 HELP_TEXT.ai 와 같은 글). 서버 POST /help/ask 의 status 마다 문구를 둡니다(docs/api.md).
  static const aiPlaceholder = '목차에 없는 것을 직접 물어보세요 (200자까지)';
  static const aiSend = '보내기';
  static const aiSending = 'AI 가 답을 찾는 중이에요…';
  static const aiLabel = 'AI 답변 · 참고용';
  static const aiLogin = '구글로 로그인하고 AI 에게 묻기';
  static const aiLoginWhy = 'AI 질문은 구글 로그인한 분께 하루 3번 무료예요. 나만의 리스트는 로그인 없이 그대로 써요.';
  static const aiLoginOff = '로그인 설정이 아직 없어요. app/env.json 에 Supabase 주소와 공개 키를 넣으면 쓸 수 있어요.';
  static const aiChecking = '로그인 확인 중…';
  static const aiLogout = '로그아웃';
  static String aiFreeLeft(int n) => '오늘 무료 $n번 남음';
  static const aiOwnKeyInUse = '내 Gemini 키로 묻는 중';
  static const aiTooLong = '200자까지 쓸 수 있어요.';
  static const aiLimit = '오늘 무료 3번을 다 썼어요. 내일 0시에 다시 3번 생겨요. 지금 더 물으려면 내 Gemini 키를 넣어 주세요.';
  static const aiBadKey = '넣은 Gemini 키가 맞지 않아요. 키를 확인해서 다시 넣어 주세요.';
  static const aiUnavailable = '지금은 AI 가 답하기 어려워요. 목차에서 골라 주세요.';
  static const aiRelogin = '로그인이 풀렸어요. 다시 로그인해 주세요.';
  static const aiOffline = '서버에 닿지 않아요. 잠시 뒤 다시 보내거나 목차에서 골라 주세요.';
  static const aiKeyTitle = '내 Gemini 키 넣기';
  static const aiKeyHow = 'Google AI Studio(aistudio.google.com)의 「Get API key」에서 무료로 받을 수 있어요.';
  static const aiKeyGet = '키 받으러 가기';
  static const aiKeyGetUrl = 'https://aistudio.google.com/apikey';
  static const aiKeyNote = '키는 이 기기에만 저장돼요. 서버는 그 질문에만 쓰고 저장하지 않아요.';
  static const aiKeyPlaceholder = 'AIza 로 시작하는 키';
  static const aiKeySave = '저장';
  static const aiKeyClear = '키 지우기';

  static String status(HelpStatus s) => switch (s) {
    HelpStatus.ready => '지금 있어요',
    HelpStatus.partial => '일부만 있어요',
    HelpStatus.soon => '준비 중이에요',
  };

  static const topics = <HelpTopic>[
    HelpTopic(
      id: 'home',
      title: '홈',
      summary:
          '제주 문화생활 추천 및 주요 소식 안내. 표지 아래 오늘 날씨 → 어디로 · 무엇을 · 언제 → 지도 → 분야 아홉 칸 순서예요. 조건을 고르면 지도에 맞는 곳만 핀으로 보여요.',
      link: HelpLink(0, '홈'),
      questions: [
        HelpQuestion(
          '오늘 · 이번 주말에 갈 만한 곳은요?',
          '홈의 「언제 갈까요」에서 오늘 · 이번 주말 · 날짜 고르기를 누르면 그때 열리는 곳만 지도에 남아요. 그날 비 소식이 있으면 「실내만 보기」를 권해 드려요.',
          HelpStatus.ready,
        ),
        HelpQuestion(
          '지역별로 볼 수 있나요?',
          '홈의 「어디로」에서 제주시 · 서귀포시를 고를 수 있어요. 지도를 확대하면 읍 · 면 · 동 경계와 이름도 보여요.',
          HelpStatus.ready,
        ),
        HelpQuestion(
          '계절별 추천이 있나요?',
          '달을 고르면 그 달에 열리는 문화생활만 볼 수 있어요. 계절로 묶어 추천하는 기능은 아직 준비 중이에요.',
          HelpStatus.partial,
        ),
        HelpQuestion(
          '인기 · 신규 추천이 있나요?',
          '아직 없어요. 조회수나 등록일 자료를 모으지 않아서, 지금은 곧 열리는 순서로 보여 드려요.',
          HelpStatus.soon,
        ),
      ],
    ),
    HelpTopic(
      id: 'culture',
      title: '문화생활',
      summary:
          '문화생활 검색 및 참여 정보 안내. 위 분야 줄에서 아홉 분야 중 하나를 고르고, 큰 카드를 옆으로 넘겨 보세요. 카드를 누르면 공식 정보 · 꿀팁 · 장소 안내가 나와요.',
      link: HelpLink(1, '문화생활'),
      questions: [
        HelpQuestion(
          '이번 달 새로 등록된 문화생활은요?',
          '아직 등록한 날짜를 모으지 않아 「새로 등록된 것」만 따로 볼 수는 없어요. 준비 중이에요.',
          HelpStatus.soon,
        ),
        HelpQuestion(
          '마감 임박한 문화생활만 볼 수 있나요?',
          '마감 임박만 모아 보는 기능은 준비 중이에요. 지금은 카드와 상세에서 기간을 확인해 주세요.',
          HelpStatus.soon,
        ),
        HelpQuestion(
          '참여 정보가 바뀐 곳을 알 수 있나요?',
          '바뀐 내용을 알려 주는 기능은 아직 없어요. 일정은 바뀔 수 있으니 상세의 「공식 안내 보기」로 확인해 주세요.',
          HelpStatus.soon,
        ),
      ],
    ),
    HelpTopic(
      id: 'special',
      title: '특별한 제주',
      summary:
          '제주만의 지역 문화와 숨은 콘텐츠 소개. 오일장 · 오름 · 해수욕장 · 올레길 · 향토음식 · 신화와 박물관처럼 언제 가도 그 자리에 있는 제주를 모았어요.',
      link: HelpLink(2, '특별한 제주'),
      questions: [
        HelpQuestion(
          '이 문화생활에 얽힌 제주 이야기가 있나요?',
          '행사마다 제주 이야기를 붙이는 기능은 준비 중이에요. 제주 신화가 궁금하면 「신화와 박물관」 칸을 둘러보세요.',
          HelpStatus.soon,
        ),
        HelpQuestion(
          '숨은 명소와 지역 문화를 보고 싶어요',
          '특별한 제주 탭의 여섯 칸에서 볼 수 있어요. 오일장은 오늘 열리는 장을 알려 주고, 지도 핀을 누르면 이름이 보여요.',
          HelpStatus.ready,
        ),
        HelpQuestion(
          '소상공인 · 지역 작가 콘텐츠도 있나요?',
          '아직 없어요. 지금은 제주도가 지정한 향토음식점을 「향토음식」 칸에서 볼 수 있어요.',
          HelpStatus.soon,
        ),
      ],
    ),
    HelpTopic(
      id: 'my',
      title: '나만의 리스트',
      summary: '관심 콘텐츠 저장 방법과 개인 취향 관리. 로그인 없이 이 기기(브라우저)에만 저장돼요. 다른 기기와는 리스트가 따로예요.',
      link: HelpLink(3, '나만의 리스트'),
      questions: [
        HelpQuestion(
          '가고 싶은 곳 · 다녀온 곳은 어떻게 나눠요?',
          '카드의 하트를 누르면 「가고 싶은 곳」에 담겨요. 카드 아래에서 다녀온 날을 고르고 「다녀왔어요」를 누르면 「다녀온 곳」으로 옮겨지고, 「되돌리기」로 다시 돌릴 수 있어요.',
          HelpStatus.ready,
        ),
        HelpQuestion(
          '후기는 어떻게 써요?',
          '「다녀왔어요」로 기록한 곳의 상세 화면 맨 아래 「방문 후기」에서 구글로 로그인한 뒤 써요. 나만의 리스트 「다녀온 곳」 카드의 「후기 쓰기」를 누르면 바로 가요. 별점 대신 감정 하나와 제주어 태그를 붙일 수 있고, 내 글은 고치거나 지울 수 있어요. 읽기는 누구나 할 수 있어요.',
          HelpStatus.ready,
        ),
        HelpQuestion(
          '캘린더 꿀팁이 있나요?',
          '가고 싶은 곳 카드 아래에서 「갈 날」을 고르면 캘린더에 점이 찍혀요. 제목 옆 「캘린더」를 누르면 행사 기간 띠 · 갈 날 · 다녀온 날을 한 달에 모아 보고, 날짜를 누르면 그날의 곳이 보여요.',
          HelpStatus.ready,
        ),
      ],
    ),
    HelpTopic(
      id: 'faq',
      title: '자주 묻는 질문',
      summary: '주차 · 편의시설 · 제주 교통 · 관광지 순환버스에 대해 지금 알려 드릴 수 있는 것을 모았어요.',
      questions: [
        HelpQuestion(
          '주차할 곳이 있나요?',
          '일부만 있어요. 오일장 · 오름 카드에 주차장 표시가, 해수욕장 상세에 주차 대수가 있고, 제주문예회관 · 제주돌문화공원 행사는 상세의 「장소 안내」에서 볼 수 있어요. 다른 곳은 공식 안내로 확인해 주세요.',
          HelpStatus.partial,
        ),
        HelpQuestion(
          '화장실 같은 편의시설은요?',
          '오일장 · 오름 카드에 화장실, 해수욕장 카드에 샤워장 표시가 있어요. 다른 곳의 편의시설 정보는 아직 모으지 못했어요.',
          HelpStatus.partial,
        ),
        HelpQuestion(
          '제주에서 버스로 갈 수 있나요?',
          '제주문예회관 · 제주돌문화공원 행사 상세에만 버스 노선 안내가 있어요. 다른 곳의 교통 안내는 준비 중이에요.',
          HelpStatus.partial,
        ),
        HelpQuestion('관광지 순환버스 정보가 있나요?', '아직 순환버스 자료가 없어요. 준비 중이에요.', HelpStatus.soon),
      ],
    ),
  ];
}

/// 처리방침 한 절(제목 + 항목들)
class PrivacySection {
  const PrivacySection(this.h, this.items);
  final String h;
  final List<String> items;
}

/// 개인정보 처리방침 · 수집 · 이용 동의 문구(웹 brand.ts 의 PRIVACY_TEXT 와 같은 글).
/// 학습용 초안입니다 — 법률 검토를 받은 문서가 아닙니다.
/// 받는 항목을 바꾸면 이 글과 logic/consent.dart 의 consentVersion 을 함께 올립니다.
class PrivacyText {
  static const title = '개인정보 처리방침';
  static const draftNote = '학습용 초안입니다. 법률 검토를 받은 문서가 아니며 실제 서비스에는 그대로 쓰지 마세요.';
  static const effective = '시행일 2026년 12월 7일';
  static const intro =
      'JEJU MOMENT 는 구글 로그인을 한 분께만 개인정보를 받습니다. 로그인하지 않으면 개인정보를 받지 않으며, 나만의 리스트(가고 싶은 곳 · 다녀온 곳 · 갈 날)는 이 기기에만 저장돼 서버로 보내지 않습니다.';
  static const sections = [
    PrivacySection('1. 받는 항목', [
      '구글 계정 정보: 이메일, 이름, 프로필 사진 주소, 구글 계정 고유번호',
      '이용 기록: 도움말 AI 를 날짜별로 몇 번 썼는지(질문 내용은 저장하지 않음)',
      '방문 후기: 직접 쓴 글 · 고른 감정 · 제주어 태그 · 쓴 시각, 신고 기록(누가 어떤 후기를 신고했는지)',
    ]),
    PrivacySection('2. 쓰는 목적', [
      '로그인한 사람이 맞는지 확인',
      '도움말 AI 하루 무료 횟수(3번) 세기',
      '방문 후기를 보여 주기(작성자는 이메일 앞 두 글자 + ** 로만 공개), 내 글만 고치거나 지우게 하기, 같은 사람의 겹친 신고 막기',
    ]),
    PrivacySection('3. 보관 기간', [
      '회원 탈퇴(계정 삭제)를 요청할 때까지. 계정을 지우면 이용 기록 · 후기 · 신고 기록도 함께 지웁니다.',
      '후기는 직접 지우면 바로 지웁니다. 서로 다른 3명이 신고한 후기는 목록에서 숨깁니다.',
    ]),
    PrivacySection('4. 맡기는 곳(처리 위탁 · 국외 이전)', [
      'Supabase — 로그인 계정과 DB 보관(해외 서버)',
      'Google — 구글 로그인, Gemini(AI 질문을 보내 답을 받음, 해외 서버)',
      'Vercel — 웹 · 서버 실행(해외 서버)',
    ]),
    PrivacySection('5. 저장하지 않는 것', ['AI 에게 보낸 질문과 답', '직접 넣은 본인 Gemini 키 — 이 기기에만 두고, 질문할 때만 서버를 거쳐 Google 로 보냅니다']),
    PrivacySection('6. 내 권리', [
      '동의하지 않아도 됩니다. 그러면 AI 질문과 후기 쓰기 · 신고만 쓸 수 없고, 후기 읽기를 포함한 나머지 기능은 그대로 씁니다.',
      '언제든 로그아웃할 수 있고, 아래 연락처로 열람 · 삭제(탈퇴)를 요청할 수 있습니다.',
    ]),
    PrivacySection('7. 문의', ['개인정보 담당: (연락처를 적어 주세요)']),
  ];

  // 로그인 전 동의 칸
  static const consentTitle = '개인정보 수집 · 이용 동의';
  static const consentRows = [
    ('받는 항목', '이메일, 이름, 프로필 사진, 구글 계정 고유번호, AI 사용 횟수, 직접 쓴 후기 · 신고 기록'),
    ('쓰는 목적', '로그인 확인, AI 질문 하루 무료 횟수 세기, 후기 보여 주기(작성자는 이메일 앞 두 글자만 공개)'),
    ('보관 기간', '회원 탈퇴(계정 삭제)까지'),
  ];
  static const consentRefuse = '동의하지 않아도 돼요. 그러면 AI 질문과 후기 쓰기만 쓸 수 없어요.';
  static const consentCheck = '(필수) 위 내용에 동의합니다';
  static const consentPolicyLink = '개인정보 처리방침 전문 보기';
  static const consentCancel = '취소';
  static const consentAgree = '동의하고 구글로 로그인';
}

/// 방문 후기 칸(문화생활 · 특별한 제주 상세 아래) 문구
class ReviewText {
  static const heading = '방문 후기';
  static String count(int n) => '$n개';
  static const loading = '후기를 불러오는 중이에요...';
  static const loadError = '후기를 불러오지 못했어요.';
  static const retry = '다시 불러오기';
  static const empty = '아직 후기가 없어요. 첫 후기를 남겨 보세요.';
  static const summaryHint = '다녀온 사람들의 마음';

  // 쓰기 자리
  static const off = '로그인을 쓸 수 없는 상태라 후기는 읽기만 할 수 있어요.';
  static const login = '구글로 로그인하고 후기 쓰기';
  static const loginWhy = '구글로 로그인하면 쓴 글을 그대로 남길 수 있어요. 후기는 이 휴대폰에서 「다녀온 곳」으로 기록한 곳에만 쓸 수 있어요.';
  static const needLogin = '로그인해야 후기를 남길 수 있어요';
  static const loginButton = '구글로 로그인';
  static const notVisited = '「나만의 리스트」에서 「다녀왔어요」를 누른 곳에만 후기를 쓸 수 있어요.';
  static const writeHeading = '내 후기 쓰기';
  static const editHeading = '내 후기 고치기';
  static const placeholder = '어땠는지 짧게 남겨 주세요';
  static const emotionLabel = '그때 마음(하나만, 안 골라도 돼요)';
  static String tagLabel(int max) => '제주어 태그(최대 $max개)';
  static String length(int n, int max) => '$n/$max';
  static String tooLong(int max) => '$max자까지 쓸 수 있어요.';
  static const submit = '후기 남기기';
  static const save = '고친 내용 저장';
  static const cancel = '취소';
  static const mineLabel = '내 후기';
  static const edit = '수정';
  static const delete = '삭제';
  static const edited = '(수정됨)';
  static const deleteConfirm = '내 후기를 지울까요? 지우면 되돌릴 수 없어요.';
  static const report = '신고';
  static const reportConfirm = '이 후기를 신고할까요? 여러 사람이 신고하면 숨겨져요.';
  static const reportLogin = '로그인하면 신고할 수 있어요.';
  static const reported = '신고했어요. 살펴볼게요.';
  static const hidden = '신고가 모여 이 후기를 숨겼어요.';
  static const saved = '후기를 남겼어요.';
  static const updated = '후기를 고쳤어요.';
  static const deleted = '후기를 지웠어요.';
  static const logout = '로그아웃';

  // 서버 오류 안내(400 금칙어 등은 서버 문구를 그대로)
  static const relogin = '로그인이 끝났어요. 다시 로그인해 주세요.';
  static const gone = '후기를 찾을 수 없어요. 이미 지워졌을 수 있어요.';
  static const already = '이미 이곳에 후기를 남겼어요. 내 후기를 고쳐 주세요.';
  static const invalid = '글은 1~300자로, 감정은 목록에서 골라 주세요.';

  // 나만의 리스트 「다녀온 곳」 카드 아래 버튼
  static const writeButton = '후기 쓰기';
}

/// 홈 표지 오른쪽 위 로그인 · 로그아웃 단추(웹 brand.ts ACCOUNT_TEXT)
class AccountText {
  static const login = '로그인';
  static const logout = '로그아웃';
  static String hello(String name) => '$name 님';
}
