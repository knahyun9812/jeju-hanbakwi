// 축제 · 팝업 카드 사진. 모두 Wikimedia Commons 에서 "CC0" 또는 "Public domain"(퍼블릭 도메인)으로
// 표시된 사진만 골랐습니다(2026-12-01 Commons API 의 라이선스 정보로 확인). 저작권 표시 의무는 없지만,
// 어디서 왔는지 알 수 있게 원본 페이지(page)와 라이선스를 함께 적어 카드에 작게 보여 줍니다.
//
// 축제 현장 사진이 아니라 "분위기를 보여 주는 사진"입니다(예: 유채꽃축제 → 유채꽃 들판).
// 새 사진을 더할 때도 CC0 · 퍼블릭 도메인인지 원본 페이지에서 확인한 뒤 여기에 한 줄 더합니다.

export type FestivalImage = {
  /** 960px 너비 썸네일 주소 */
  src: string;
  /** 사진 설명(화면 낭독기용) */
  alt: string;
  license: "CC0" | "퍼블릭 도메인";
  /** Commons 원본 페이지 */
  page: string;
};

const THUMB = "https://upload.wikimedia.org/wikipedia/commons/thumb/";
const PAGE = "https://commons.wikimedia.org/wiki/File:";

/** path 는 "a/ab/파일이름" 모양(Commons 가 정한 폴더 + 파일 이름, 주소용으로 바꾼 글자 그대로). */
function commons(path: string, alt: string, license: FestivalImage["license"]): FestivalImage {
  const file = path.split("/")[2];
  return { src: `${THUMB}${path}/960px-${file}`, alt, license, page: `${PAGE}${file}` };
}

export const FESTIVAL_IMAGES = {
  busiri: commons(
    "e/ec/Naturalis_Biodiversity_Center_-_RMNH.ART.484_-_Seriola_quinqueradiata_Temminck_and_Schlegel_-_Y%C5%ABshi_Ishizaki_-_Cock_Blomhoff_Collection_-_pencil_drawing_-_water_colour.jpg",
    "방어류 물고기를 그린 옛 수채화",
    "퍼블릭 도메인",
  ),
  bomok: commons(
    "a/a3/Hiroshige_A_Shoal_of_Fishes_Fugu_Yellowtail.jpg",
    "물고기 떼를 그린 옛 목판화",
    "퍼블릭 도메인",
  ),
  cherry: commons("d/d2/Cherry_blossom_at_Yoyogi_Park_during_covid-19.jpg", "벚나무 아래 꽃길", "CC0"),
  canola: commons(
    "a/ac/Belalie_North._Spring_crop_of_canola_in_flower._%2831043024448%29.jpg",
    "노란 유채꽃 들판",
    "CC0",
  ),
  barley: commons("c/c6/Barley_field%2C_Ehrenbach%2C_from_trail.jpg", "바람에 흔들리는 보리밭", "CC0"),
  hallasan: commons("1/1a/Hallasan_2.jpg", "한라산 백록담", "퍼블릭 도메인"),
  fireworks: commons("f/f5/Fireworks_display_at_night.jpg", "밤하늘의 불꽃놀이", "CC0"),
  gwandeokjeong: commons("e/e6/Gwandeokjeong_01.JPG", "제주 관덕정", "퍼블릭 도메인"),
  citrus: commons("f/f2/Citrus_reticulata.jpg", "잘 익은 귤 한 알", "퍼블릭 도메인"),
  hydrangea: commons("a/a6/White_hydrangea_flowers.png", "하얀 수국", "CC0"),
  buckwheat: commons("e/ec/Dwarf_Buckwheat_-_Craters_of_the_Moon%2C_Idaho.jpg", "하얀 메밀꽃", "CC0"),
  coast: commons("2/29/Jeju_olle_road.JPG", "제주 바닷가 현무암 해안", "퍼블릭 도메인"),
  busking: commons("2/21/Singer_street_music_in_Olinda.jpg", "거리에서 노래하는 음악가", "CC0"),
  dance: commons("9/9c/Korean_Traditional_Dance.jpg", "한국 전통 춤 공연", "CC0"),
  lighthouse: commons("3/37/Lighthouse_in_Jeju_Island.jpg", "제주 포구의 빨간 등대", "CC0"),
  seongsan: commons("f/f8/Seongsan%2C_Jeju_Island.jpg", "성산 마을과 바다", "CC0"),
  toys: commons("5/5c/Two_tin_toy_movable_figures%2C_pic4.JPG", "양철 장난감 인형 둘", "CC0"),
  christmasMarket: commons("6/68/Anderlecht_Christmas_Market_%281%29.jpg", "불 밝힌 크리스마스 마켓", "CC0"),
  mandarin: commons("2/2f/Citrus_reticulata_fruit_2009_G1.jpg", "그릇에 담긴 귤", "퍼블릭 도메인"),
  displayWindow: commons(
    "8/8b/Model_railway_in_%22Wishing_Well%22_display_window.jpg",
    "작은 모형이 놓인 가게 진열창",
    "CC0",
  ),
} satisfies Record<string, FestivalImage>;
