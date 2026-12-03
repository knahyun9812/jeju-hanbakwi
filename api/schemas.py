"""주고받는 자료의 모양. docs/api.md 와 같아야 합니다."""

from typing import Annotated

from pydantic import BaseModel, Field, StringConstraints


class Spot(BaseModel):
    id: int
    title: str
    category: str
    area: str
    address: str = ""
    lat: float | None = None
    lng: float | None = None
    image_url: str | None = None
    image_credit: str | None = None       # 사진 출처 표시 (저작자 · 라이선스)
    image_source_url: str | None = None   # 사진 원본 설명 쪽 주소
    overview: str = ""
    one_liner: str = ""
    theme_tags: list[str] = []
    indoor: bool = False


class SpotList(BaseModel):
    items: list[Spot]
    total: int
    page: int
    size: int


class Meta(BaseModel):
    themes: list[str]
    areas: list[str]
    categories: list[str]


# ---------------------------------------------------------------- 지역축제 · 팝업 (내 주제)

class Period(BaseModel):
    start: str   # "2026-04-04"
    end: str


class FestivalImage(BaseModel):
    src: str
    alt: str = ""
    license: str = ""
    page: str | None = None   # 사진 원본 설명 쪽


class Festival(BaseModel):
    id: str
    kind: str                       # festival · popup · exhibition(전시) · performance(공연) · sport(스포츠)
    genre: str = "festival"         # 분야별로 보기 칸: art · music · film · festival · hobby · space · nature · heritage · popup
    icon: str
    name: str
    region: str
    place: str = ""
    lat: float
    lng: float
    months: list[int]               # 열리는 달 (기간에서 계산)
    dates: Period | None = None     # 팝업 · 전시 · 공연: 열리는 기간
    last_held: Period | None = None # 축제만: 공공데이터의 올해 개최 기간
    homepage: str | None = None
    summary: str = ""
    highlights: list[str] = []
    tags: list[str] = []
    source: str = ""
    indoor: bool | None = None      # 실내 true · 야외 false · 모름 null (006_festival_indoor.sql)
    image: FestivalImage | None = None


class InfoItem(BaseModel):
    label: str   # "기간", "장소", "시간" …
    value: str


class VenueGuide(BaseModel):
    name: str          # 제주문예회관
    address: str
    notes: list[str]   # 교통 · 관람 시간 · 휴관일 (공식 누리집에서 확인한 것만)
    page: str          # 공식 안내 쪽


class FestivalDetail(Festival):
    info: list[InfoItem]          # 공식 정보 표
    tips: list[str]               # 공식 데이터로 계산한 꿀팁 (지어내지 않음)
    venue: VenueGuide | None = None


class AiTips(BaseModel):
    tips: list[str]   # AI 가 공식 정보만 바탕으로 만든 참고용 팁 (방문 후기가 아님)
    status: str       # ok(새로 만듦) · cached(저장해 둔 것) · unavailable(키 없음 · 실패)
    model: str = ""


class HelpQuestion(BaseModel):
    # 앞뒤 빈칸을 빼고 1 ~ 200자. 짧은 사용법 질문이면 충분하고 AI 비용도 아낍니다
    question: Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=200)]


class HelpAnswer(BaseModel):
    answer: str     # AI 가 도움말 지식만 근거로 만든 답. ok 가 아니면 빈 글자
    status: str     # ok · limit(무료 다 씀) · bad_key(본인 키 거절) · unavailable(서버 키 없음 · 실패)
    free_left: int  # 오늘 남은 무료 횟수


class HelpUsage(BaseModel):
    free_limit: int
    free_left: int


class User(BaseModel):
    id: str               # Supabase 가 확인해 준 사용자 ID (화면이 보낸 값이 아님)
    email: str | None = None


class FestivalList(BaseModel):
    items: list[Festival]
    total: int


# ---------------------------------------------------------------- 날씨 (GET /weather)

class WeatherDay(BaseModel):
    date: str          # "2026-12-01"
    label: str         # 맑음 · 흐림 · 비 · 눈 · 안개
    icon: str          # sun · cloud · rain · snow · fog
    temp_min: float
    temp_max: float
    rain_prob: int     # 강수 확률(%)


class WeatherArea(BaseModel):
    area: str          # 제주시 · 서귀포시
    days: list[WeatherDay]


class Weather(BaseModel):
    rainy_today: bool
    message: str
    areas: list[WeatherArea]


# ---------------------------------------------------------------- 특별한 제주 (GET /local)

class LocalPlace(BaseModel):
    id: str
    section: str                    # market · oreum · beach · olle · food · myth
    icon: str
    name: str
    region: str
    address: str = ""
    lat: float
    lng: float
    summary: str = ""
    tags: list[str] = []
    info: list[InfoItem] = []       # 상세 표의 줄 (장날 · 쉬는 날 · 거리 …)
    homepage: str | None = None
    source: str = "공공데이터"
    market_days: list[int] | None = None   # 오일장만: 장날 끝자리
    next_market_day: str | None = None     # 오일장만: 오늘부터 가장 가까운 장날
    course: dict | None = None             # 올레길만
    oreum: dict | None = None              # 오름만
    beach: dict | None = None              # 해수욕장만
    menus: list[str] | None = None         # 향토음식만


class LocalPlaceList(BaseModel):
    items: list[LocalPlace]
    total: int
