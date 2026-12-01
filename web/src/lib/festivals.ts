// 제주 지역축제 · 팝업 화면에 쓰는 자료 모양과 계산 함수.
//
// 자료 출처
// - 축제: 공공데이터포털 "전국문화축제표준데이터"(문화체육관광부 · 지자체 제공, 데이터기준일 2026-07 ~ 10)에서
//   소재지 주소가 "제주특별자치도" 인 42건 가운데 축제다운 16건을 골라 옮겼습니다.
//   https://www.data.go.kr/data/15013104/standard.do (스포츠 대회 · 같은 행사의 회차 반복 · 좌표 없는 것은 뺐습니다)
// - 팝업: 공공데이터에 없어서 화면 구성을 위해 지어낸 예시입니다. 이름 끝에 "(예시)" 를 붙였습니다.
// - 사진: Wikimedia Commons 에서 CC0 또는 퍼블릭 도메인으로 표시된 것만 씁니다(lib/festivalImages.ts).
//
// 지금은 서버(api)에 축제 주소가 없어서 아래 FESTIVALS 를 "임시 데이터"로 씁니다.
// 서버에 GET /festivals 가 생기면 이 표는 지우고 lib/api.ts 에서 불러오게 바꿉니다.
//
// 축제와 팝업의 차이: 축제는 해마다 비슷한 때 다시 열리므로 "달(months)"로 셉니다(올해 날짜는 lastHeld 에 남김).
// 팝업은 한 번만 정해진 날짜에 열리므로 "기간(dates)"으로 세고, 끝나면 목록·지도에서 숨깁니다.
import { FESTIVAL_IMAGES, type FestivalImage } from "./festivalImages";

export type FestivalTag = "팝업" | "크리스마스" | "꽃" | "바다" | "먹거리" | "전통문화" | "특산품" | "공연";

/** 기간. 날짜는 "2026-12-05" 처럼 적습니다(글자 그대로 크기 비교가 됩니다). */
export type PopupDates = { start: string; end: string };

/**
 * 지도 핀 · 카드에 그릴 픽토그램 이름. 축제는 그 축제를 대표하는 것(자리돔 → 물고기, 감귤꽃 → 귤),
 * 팝업은 모두 "store"(가게). 이름 → 실제 아이콘 연결은 components/festivalIcons.ts 한 곳에서 합니다.
 */
export type FestivalIcon =
  | "blossom"
  | "flower"
  | "wheat"
  | "sprout"
  | "waves"
  | "drama"
  | "music"
  | "landmark"
  | "sparkles"
  | "fish"
  | "citrus"
  | "store";

export type Festival = {
  id: string;
  icon: FestivalIcon;
  name: string;
  region: "제주시" | "서귀포시";
  place: string;
  /** 지도에 찍을 위치(위도 · 경도). 축제는 공공데이터의 좌표 그대로입니다. */
  lat: number;
  lng: number;
  /** 열리는 달(1~12). 해를 넘기면 [12, 1] 처럼 적습니다. 기간에서 monthsBetween 으로 만듭니다. */
  months: number[];
  /** 팝업만 있음. 없으면 해마다 열리는 축제입니다. */
  dates?: PopupDates;
  /** 축제만 있음. 공공데이터에 적힌 올해 개최 기간(내년 날짜는 공식 안내로 다시 확인해야 합니다). */
  lastHeld?: PopupDates;
  /** 공식 안내 주소(공공데이터에 있을 때만) */
  homepage?: string;
  summary: string;
  highlights: string[]; // 즐길 거리 · 먹거리
  tags: FestivalTag[];
  /** 카드 사진. 없으면 분류 색 + 픽토그램 "대체 그림"을 그립니다. */
  image?: FestivalImage;
};

/** 기간에 걸친 달 목록: 2026-11-20 ~ 2027-01-04 → [11, 12, 1] */
export function monthsBetween(start: string, end: string): number[] {
  const months: number[] = [];
  let year = Number(start.slice(0, 4));
  let month = Number(start.slice(5, 7));
  const endYear = Number(end.slice(0, 4));
  const endMonth = Number(end.slice(5, 7));
  while (year < endYear || (year === endYear && month <= endMonth)) {
    months.push(month);
    month += 1;
    if (month > 12) {
      month = 1;
      year += 1;
    }
  }
  return months;
}

/** 축제 하나를 만듭니다. 열리는 달(months)은 올해 개최 기간(lastHeld)에서 자동으로 채웁니다. */
function festival(item: Omit<Festival, "months" | "dates" | "lastHeld"> & { lastHeld: PopupDates }): Festival {
  return { ...item, months: monthsBetween(item.lastHeld.start, item.lastHeld.end) };
}

/** 팝업 하나를 만듭니다. 달(months)은 기간에서 자동으로 채우고, "팝업" 분류와 가게 아이콘을 붙입니다. */
function popup(
  item: Omit<Festival, "icon" | "months" | "dates" | "tags" | "lastHeld"> & { dates: PopupDates; tags: FestivalTag[] },
): Festival {
  return { ...item, icon: "store", months: monthsBetween(item.dates.start, item.dates.end), tags: ["팝업", ...item.tags] };
}

export type Specialty = { name: string; season: string; festivalId: string };

/** 위쪽 분류 줄. tag 가 null 이면 "전체". */
export const FESTIVAL_CATEGORIES: { label: string; tag: FestivalTag | null }[] = [
  { label: "전체", tag: null },
  { label: "팝업", tag: "팝업" },
  { label: "크리스마스", tag: "크리스마스" },
  { label: "꽃 축제", tag: "꽃" },
  { label: "바다", tag: "바다" },
  { label: "먹거리", tag: "먹거리" },
  { label: "전통문화", tag: "전통문화" },
  { label: "특산품", tag: "특산품" },
  { label: "공연 · 야경", tag: "공연" },
];

export const FESTIVAL_REGIONS = ["전체", "제주시", "서귀포시"] as const;
export type FestivalRegion = (typeof FESTIVAL_REGIONS)[number];

export const FESTIVALS: Festival[] = [
  // ── 공공데이터(전국문화축제표준데이터)의 제주 축제. 이름 · 장소 · 기간 · 좌표 · 홈페이지는 원본 그대로,
  //    한 줄 소개와 즐길 거리는 원본 "축제내용"을 읽기 쉽게 다듬은 것입니다. ──
  festival({
    id: "busiri",
    icon: "fish",
    name: "송산동 부시리 축제",
    region: "서귀포시",
    place: "서귀포 자구리 문화예술공원",
    lat: 33.24144151,
    lng: 126.5668484,
    lastHeld: { start: "2026-02-06", end: "2026-02-07" },
    homepage: "https://www.jejubusiri.com/",
    summary: "겨울 서귀포 앞바다에서 잡은 부시리를 회로 맛보고 요리 시연도 보는 항구 마을 축제.",
    highlights: ["드라이브스루 회 판매", "요리 시연회", "초대 가수 공연"],
    tags: ["바다", "먹거리", "특산품"],
    image: FESTIVAL_IMAGES.busiri,
  }),
  festival({
    id: "sinpung-cherry",
    icon: "blossom",
    name: "신풍 벚꽃터널 축제",
    region: "서귀포시",
    place: "성산읍 신풍리 풍요정원",
    lat: 33.37865988,
    lng: 126.8153098,
    lastHeld: { start: "2026-03-28", end: "2026-03-29" },
    summary: "벚꽃 터널 아래에서 피크닉을 즐기고 마을 장터를 구경하는 봄 축제.",
    highlights: ["피크닉 존", "플리마켓", "마을 공연"],
    tags: ["꽃", "먹거리"],
    image: FESTIVAL_IMAGES.cherry,
  }),
  festival({
    id: "canola",
    icon: "flower",
    name: "서귀포 유채꽃축제",
    region: "서귀포시",
    place: "표선면 가시리 조랑말체험공원 일대",
    lat: 33.38309593,
    lng: 126.7362847,
    lastHeld: { start: "2026-04-04", end: "2026-04-05" },
    homepage: "https://www.sgpcanola.com/",
    summary: "노란 유채꽃 광장을 밤까지 열고, 꽃길을 달리는 유채 RUN 도 열리는 봄 축제.",
    highlights: ["유채꽃 광장 야간 개장", "유채 RUN", "원데이 클래스"],
    tags: ["꽃"],
    image: FESTIVAL_IMAGES.canola,
  }),
  festival({
    id: "gapado",
    icon: "wheat",
    name: "가파도 청보리축제",
    region: "서귀포시",
    place: "대정읍 가파리 일원",
    lat: 33.17314934,
    lng: 126.2682153,
    lastHeld: { start: "2026-04-17", end: "2026-05-17" },
    homepage: "https://www.seogwipo.go.kr/tourismculture/destination/festival/greenbarley.htm",
    summary: "배를 타고 들어가 섬 가득한 초록 보리밭 올레길을 걷는 한 달짜리 축제.",
    highlights: ["청보리밭 올레길", "연날리기", "특산품 판매"],
    tags: ["꽃", "바다", "특산품"],
    image: FESTIVAL_IMAGES.barley,
  }),
  festival({
    id: "gosari",
    icon: "sprout",
    name: "한라산 청정 고사리축제",
    region: "서귀포시",
    place: "남원읍 머체왓방문객센터",
    lat: 33.33052259,
    lng: 126.6738998,
    lastHeld: { start: "2026-04-18", end: "2026-04-19" },
    summary: "봄비 뒤 한라산 자락에 돋은 고사리를 직접 꺾어 보는 들판 축제.",
    highlights: ["고사리 꺾기", "고사리 음식", "특산품 장터"],
    tags: ["특산품", "먹거리"],
    image: FESTIVAL_IMAGES.hallasan,
  }),
  festival({
    id: "saeyeon-show",
    icon: "sparkles",
    name: "새연교 주말 공연 「금토 새연쇼」",
    region: "서귀포시",
    place: "서귀포 새연교 일대",
    lat: 33.23979542,
    lng: 126.5582661,
    lastHeld: { start: "2026-04-25", end: "2026-10-31" },
    summary: "밤바다와 새연교 조명을 배경으로 금 · 토요일마다 공연 · 불꽃쇼 · 음악분수가 열려요.",
    highlights: ["라이브 공연", "불꽃쇼", "음악분수쇼"],
    tags: ["공연", "바다"],
    image: FESTIVAL_IMAGES.fireworks,
  }),
  festival({
    id: "mokgwana-night",
    icon: "landmark",
    name: "제주목 관아 야간개장",
    region: "제주시",
    place: "제주목 관아 및 관덕정 일원",
    lat: 33.51446674,
    lng: 126.5229474,
    lastHeld: { start: "2026-05-01", end: "2026-10-31" },
    summary: "조선 시대 제주 관청 마당을 밤에 걸으며 버스킹과 수문장 교대식을 봐요.",
    highlights: ["야간 산책", "귤림별곡 버스킹", "수문장 교대 의식"],
    tags: ["전통문화", "공연"],
    image: FESTIVAL_IMAGES.gwandeokjeong,
  }),
  festival({
    id: "hyodon-citrus-blossom",
    icon: "citrus",
    name: "효돈 감귤꽃축제",
    region: "서귀포시",
    place: "서귀포 감귤박물관 야외공연장",
    lat: 33.27159304,
    lng: 126.6074285,
    lastHeld: { start: "2026-05-16", end: "2026-05-17" },
    homepage: "https://www.seogwipo.go.kr/local/hyodon/notice.htm?act=view&seq=153757861",
    summary: "귤꽃 향기가 퍼지는 5월, 감귤 마을 길을 걷고 감귤 먹거리를 맛봐요.",
    highlights: ["감귤꽃 향기 따라 걷기", "감귤 체험", "감귤 먹거리"],
    tags: ["꽃", "특산품", "먹거리"],
    image: FESTIVAL_IMAGES.citrus,
  }),
  festival({
    id: "honinji-hydrangea",
    icon: "flower",
    name: "수국과 공연이 꽃피는 혼인지",
    region: "서귀포시",
    place: "성산읍 온평리 혼인지 일대",
    lat: 33.41605786,
    lng: 126.8950647,
    lastHeld: { start: "2026-05-21", end: "2026-06-20" },
    summary: "탐라 신화 속 혼인 장소에 수국이 피는 한 달, 전통 혼례 공연과 드론쇼가 열려요.",
    highlights: ["수국길", "전통 혼례 공연", "드론쇼"],
    tags: ["꽃", "전통문화", "공연"],
    image: FESTIVAL_IMAGES.hydrangea,
  }),
  festival({
    id: "bomok-jaridom",
    icon: "fish",
    name: "보목 자리돔축제",
    region: "서귀포시",
    place: "서귀포시 보목포구 일원",
    lat: 33.23921804,
    lng: 126.6067616,
    lastHeld: { start: "2026-05-22", end: "2026-05-24" },
    homepage: "https://bomokjaridom.com/",
    summary: "초여름 제철 자리돔을 맨손으로 잡고 자리물회를 맛보는 포구 축제.",
    highlights: ["자리돔 맨손 잡기", "먹거리 부스", "바다 플로깅"],
    tags: ["바다", "먹거리", "특산품"],
    image: FESTIVAL_IMAGES.bomok,
  }),
  festival({
    id: "memil",
    icon: "wheat",
    name: "제주 메밀축제",
    region: "서귀포시",
    place: "안덕면 광평리 일대",
    lat: 33.32808206,
    lng: 126.3796816,
    lastHeld: { start: "2026-06-06", end: "2026-06-07" },
    summary: "한라산 아래 첫 마을의 하얀 메밀꽃밭에서 메밀 염색과 퍼레이드를 즐겨요.",
    highlights: ["메밀꽃밭 퍼레이드", "메밀 염색", "메밀 음식"],
    tags: ["꽃", "특산품"],
    image: FESTIVAL_IMAGES.buckwheat,
  }),
  festival({
    id: "pyoseon-sand",
    icon: "waves",
    name: "표선해변 하얀모래축제",
    region: "서귀포시",
    place: "표선해수욕장 일대",
    lat: 33.32563394,
    lng: 126.8424107,
    lastHeld: { start: "2026-08-08", end: "2026-08-09" },
    summary: "넓은 백사장에서 광어를 맨손으로 잡고 갈치를 맛보는 여름 해변 축제.",
    highlights: ["맨손 광어 잡기", "갈치 시식회", "동아리 경연"],
    tags: ["바다", "먹거리"],
    image: FESTIVAL_IMAGES.coast,
  }),
  festival({
    id: "street-art",
    icon: "music",
    name: "제주시 거리예술제",
    region: "제주시",
    place: "칠성로상점가 · 연동 누웨마루 거리",
    lat: 33.51371216,
    lng: 126.525567,
    lastHeld: { start: "2026-09-04", end: "2026-11-13" },
    summary: "가을 내내 제주시 번화가 곳곳에서 음악 · 댄스 · 마술 거리 공연이 열려요.",
    highlights: ["거리 음악", "댄스 공연", "마술"],
    tags: ["공연"],
    image: FESTIVAL_IMAGES.busking,
  }),
  festival({
    id: "jungmun-seonnyeo",
    icon: "drama",
    name: "중문 칠선녀축제",
    region: "서귀포시",
    place: "천제연폭포 일원",
    lat: 33.2526754971,
    lng: 126.4183742424,
    lastHeld: { start: "2026-09-12", end: "2026-09-13" },
    summary: "천제연폭포에 내려왔다는 일곱 선녀 이야기를 공연과 체험으로 만나요.",
    highlights: ["칠선녀 설화 공연", "전통 체험", "폭포 산책"],
    tags: ["전통문화", "공연"],
    image: FESTIVAL_IMAGES.dance,
  }),
  festival({
    id: "soesokkak",
    icon: "waves",
    name: "쇠소깍 축제",
    region: "서귀포시",
    place: "하효항 및 쇠소깍 일원",
    lat: 33.26418405,
    lng: 126.6243187,
    lastHeld: { start: "2026-09-19", end: "2026-09-20" },
    summary: "검은 모래 해변에서 보물찾기를 하고 쇠소깍 음악제를 듣는 마을 축제.",
    highlights: ["검은 해변 보물찾기", "쇠소깍 음악제", "청소년 페스티벌"],
    tags: ["바다", "공연"],
    image: FESTIVAL_IMAGES.lighthouse,
  }),
  festival({
    id: "penguin-swim",
    icon: "waves",
    name: "서귀포 겨울바다 국제펭귄 수영대회",
    region: "서귀포시",
    place: "중문색달해수욕장",
    lat: 33.24384736,
    lng: 126.4145128,
    lastHeld: { start: "2026-01-01", end: "2026-01-01" },
    homepage: "https://jejusta.or.kr/pages.php?p=2_1_1_1",
    summary: "새해 첫날 차가운 겨울 바다에 함께 뛰어들며 한 해를 시작해요.",
    highlights: ["겨울 바다 입수", "새해 맞이 체험", "해변 이벤트"],
    tags: ["바다"],
    image: FESTIVAL_IMAGES.seongsan,
  }),

  // ── 기간 한정 팝업 (공공데이터에 없어서 이름 · 기간 · 장소 모두 화면 구성을 위해 지어낸 예시입니다) ──
  popup({
    id: "character-popup",
    name: "애니메이션 캐릭터 팝업스토어 (예시)",
    region: "제주시",
    place: "제주시 노형동 쇼핑몰 일대",
    lat: 33.485,
    lng: 126.48,
    dates: { start: "2026-11-20", end: "2027-01-04" },
    summary: "인기 애니메이션 캐릭터 굿즈와 포토존이 기간 한정으로 열리는 팝업이에요.",
    highlights: ["한정 굿즈", "캐릭터 포토존", "스탬프 투어"],
    tags: [],
    image: FESTIVAL_IMAGES.toys,
  }),
  popup({
    id: "christmas-market",
    name: "제주 크리스마스 마켓 (예시)",
    region: "제주시",
    place: "제주시 원도심 일대",
    lat: 33.511,
    lng: 126.53,
    dates: { start: "2026-12-05", end: "2026-12-25" },
    summary: "트리 조명 아래 손뜨개 · 감귤 소품 가게와 따뜻한 먹거리가 모이는 연말 장터.",
    highlights: ["트리 점등", "핸드메이드 소품", "따뜻한 음료"],
    tags: ["크리스마스", "먹거리"],
    image: FESTIVAL_IMAGES.christmasMarket,
  }),
  popup({
    id: "citrus-santa",
    name: "감귤 산타 포토존 팝업 (예시)",
    region: "서귀포시",
    place: "서귀포시 원도심 일대",
    lat: 33.247,
    lng: 126.563,
    dates: { start: "2026-12-01", end: "2026-12-31" },
    summary: "산타 모자를 쓴 감귤 캐릭터와 사진을 찍고 귤 간식을 맛보는 연말 팝업.",
    highlights: ["포토존", "귤 간식", "엽서 만들기"],
    tags: ["크리스마스", "특산품"],
    image: FESTIVAL_IMAGES.mandarin,
  }),
  popup({
    id: "winter-sea-goods",
    name: "겨울 바다 캐릭터 굿즈 팝업 (예시)",
    region: "제주시",
    place: "애월읍 해안 카페거리",
    lat: 33.463,
    lng: 126.31,
    dates: { start: "2026-12-10", end: "2027-01-15" },
    summary: "바다 동물 캐릭터 굿즈를 파는 바닷가 카페 속 작은 팝업.",
    highlights: ["캐릭터 굿즈", "오션뷰 카페", "겨울 한정 음료"],
    tags: ["바다"],
    image: FESTIVAL_IMAGES.displayWindow,
  }),
];

export const SPECIALTIES: Specialty[] = [
  { name: "부시리", season: "1 ~ 2월", festivalId: "busiri" },
  { name: "고사리", season: "4 ~ 5월", festivalId: "gosari" },
  { name: "청보리", season: "4 ~ 5월", festivalId: "gapado" },
  { name: "자리돔", season: "5 ~ 6월", festivalId: "bomok-jaridom" },
  { name: "메밀", season: "6월 · 10월", festivalId: "memil" },
  { name: "감귤", season: "11 ~ 2월", festivalId: "hyodon-citrus-blossom" },
];

/** 이번 달(1~12)을 제주(한국) 시간으로 셉니다. 서버(UTC)와 브라우저가 다른 달로 보지 않게 합니다. */
export function jejuMonth(now: Date): number {
  return Number(new Intl.DateTimeFormat("en-US", { timeZone: "Asia/Seoul", month: "numeric" }).format(now));
}

/** 오늘 날짜를 제주(한국) 시간으로 "2026-11-30" 모양으로. 팝업 기간과 글자 그대로 비교합니다. */
export function jejuToday(now: Date): string {
  // en-CA 형식이 "연-월-일" 순서라서 따로 이어 붙이지 않아도 됩니다.
  return new Intl.DateTimeFormat("en-CA", { timeZone: "Asia/Seoul", year: "numeric", month: "2-digit", day: "2-digit" }).format(now);
}

/** "2026-11-30" → 11 */
export function monthOf(date: string): number {
  return Number(date.slice(5, 7));
}

export function isPopup(festival: Pick<Festival, "dates">): boolean {
  return festival.dates !== undefined;
}

/** 이미 끝난 팝업인지(축제는 해마다 열리므로 끝나지 않음) */
export function isEnded(festival: Pick<Festival, "dates">, today: string): boolean {
  return festival.dates !== undefined && festival.dates.end < today;
}

/** 오늘 열려 있는 팝업인지 */
export function isOpenToday(festival: Pick<Festival, "dates">, today: string): boolean {
  return festival.dates !== undefined && festival.dates.start <= today && today <= festival.dates.end;
}

/** "2026-12-05" → "12.5" */
function shortDate(date: string): string {
  return `${Number(date.slice(5, 7))}.${Number(date.slice(8, 10))}`;
}

/** 카드 · 지도에 쓰는 기간 글: 팝업 "12.5 ~ 12.25", 축제 "3 ~ 4월" */
export function periodLabel(festival: Pick<Festival, "months" | "dates">): string {
  if (festival.dates) return `${shortDate(festival.dates.start)} ~ ${shortDate(festival.dates.end)}`;
  return monthsLabel(festival);
}

/** 축제의 공공데이터 개최 기록: "2026년 4.4 ~ 4.5 열림", 하루만이면 "2026년 1.1 열림". 기록이 없으면 null. */
export function lastHeldLabel(festival: Pick<Festival, "lastHeld">): string | null {
  const held = festival.lastHeld;
  if (!held) return null;
  const range = held.start === held.end ? shortDate(held.start) : `${shortDate(held.start)} ~ ${shortDate(held.end)}`;
  return `${held.start.slice(0, 4)}년 ${range} 열림`;
}

/** 카드 위 작은 표시. 팝업은 날짜로, 축제는 달로 셉니다. 알릴 것이 없으면 null. */
export function cardBadge(festival: Pick<Festival, "months" | "dates">, today: string | null): string | null {
  if (today === null) return festival.dates ? "기간 한정" : null;
  if (festival.dates) {
    if (isOpenToday(festival, today)) return "지금 열려 있어요";
    if (monthsUntil(festival, monthOf(today)) <= 1) return `${shortDate(festival.dates.start)} 시작`;
    return "기간 한정";
  }
  const left = monthsUntil(festival, monthOf(today));
  if (left === 0) return "이번 달 열려요";
  if (left === 1) return "다음 달 열려요";
  return null;
}

/** 그 달에 열리는지 */
export function isHeldIn(festival: Pick<Festival, "months">, month: number): boolean {
  return festival.months.includes(month);
}

/** 이번 달부터 몇 달 뒤에 열리는지(0 = 이번 달). 12월 → 1월은 1달 뒤로 셉니다. */
export function monthsUntil(festival: Pick<Festival, "months">, month: number): number {
  return Math.min(...festival.months.map((m) => (m - month + 12) % 12));
}

/** 열리는 달을 사람이 읽는 글로: [12, 1] → "12 ~ 1월", [10] → "10월" */
export function monthsLabel(festival: Pick<Festival, "months">): string {
  const { months } = festival;
  return months.length === 1 ? `${months[0]}월` : `${months[0]} ~ ${months[months.length - 1]}월`;
}

export type FestivalFilter = {
  tag: FestivalTag | null;
  region: FestivalRegion;
  keyword: string;
  month: number | null; // null = 모든 달
};

/**
 * 끝난 팝업을 빼고, 분류 · 지역 · 검색어(이름, 장소, 즐길 거리) · 달로 거른 뒤
 * 이번 달에 가까운 순(곧 열리는 것 먼저)으로 줄 세웁니다.
 * today 가 null 이면(서버에서 그리는 중이라 아직 모름) 끝난 팝업을 가리지 않고 1월 기준으로 줄 세웁니다.
 */
export function filterFestivals(festivals: Festival[], filter: FestivalFilter, today: string | null): Festival[] {
  const keyword = filter.keyword.trim();
  const currentMonth = today === null ? 1 : monthOf(today);
  return festivals
    .filter((f) => {
      if (today !== null && isEnded(f, today)) return false;
      if (filter.tag && !f.tags.includes(filter.tag)) return false;
      if (filter.region !== "전체" && f.region !== filter.region) return false;
      if (filter.month !== null && !isHeldIn(f, filter.month)) return false;
      if (keyword && ![f.name, f.place, ...f.highlights].join(" ").includes(keyword)) return false;
      return true;
    })
    // 같은 달이면 날짜가 있는 팝업끼리는 먼저 시작하는 것부터(축제는 날짜가 없어 원래 순서대로).
    .sort(
      (a, b) =>
        monthsUntil(a, currentMonth) - monthsUntil(b, currentMonth) ||
        (a.dates && b.dates ? a.dates.start.localeCompare(b.dates.start) : 0),
    );
}
