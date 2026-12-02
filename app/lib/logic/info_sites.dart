// 축제 · 행사 · 전시 정보가 꾸준히 올라오는 공식 사이트 목록(웹 web/src/lib/infoSites.ts 와 같음).
// 우리 자료는 날짜가 금방 지나므로, 최신 정보는 이 사이트들에서 확인하도록 안내합니다.
// 주소를 바꾸거나 더할 때는 브라우저에서 실제로 열리는지 확인한 뒤 고칩니다. (2026-11-30 확인)

class InfoSite {
  final String name; // 사이트 · 메뉴 이름
  final String owner; // 운영하는 곳
  final String summary; // 무엇을 볼 수 있는지
  final String url;
  const InfoSite({required this.name, required this.owner, required this.summary, required this.url});
}

const infoSites = [
  InfoSite(
    name: 'Visit Jeju · 축제와 행사',
    owner: '제주도 공식 관광정보 포털',
    summary: '제주의 축제 · 행사를 진행 중 · D-day 표시와 함께 모아 보여 줘요.',
    url: 'https://www.visitjeju.net/kr/festival/list?menuId=DOM_000001718007000000&cate1cd=cate0000001360',
  ),
  InfoSite(
    name: '전시달력',
    owner: '제주특별자치도 문화예술진흥원',
    summary: '문예회관 전시실 등에서 열리는 전시를 달력으로 볼 수 있어요.',
    url: 'https://www.jeju.go.kr/jejuculture/show/month2/calendar1.htm',
  ),
  InfoSite(
    name: '공연달력',
    owner: '제주특별자치도 문화예술진흥원',
    summary: '문예회관 공연 일정을 달력으로 볼 수 있어요.',
    url: 'https://www.jeju.go.kr/jejuculture/show/month1/calendar1.htm',
  ),
];
