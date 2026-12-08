"""주고받는 자료의 모양. docs/api.md 와 같아야 합니다."""

from datetime import date
from typing import Annotated, Literal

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
    next_cursor: int | None   # 다음 묶음의 cursor. 마지막 묶음이면 null (docs/api.md 「목록을 나눠 받기」)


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


class StatusCounts(BaseModel):
    """상태 칩마다 개수(진행 중 · 곧 시작 · 지난 30일)"""
    now: int
    soon: int
    past: int


class FestivalPage(FestivalList):
    next_cursor: int | None   # 다음 묶음의 cursor. 마지막 묶음이면 null (docs/api.md 「목록을 나눠 받기」)
    counts: StatusCounts      # 같은 조건에서 칩마다 개수(status 만 빼고 셈)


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


class LocalPlacePage(LocalPlaceList):
    next_cursor: int | None


# ---------------------------------------------------------------- 후기 (GET · POST /reviews)

ReviewBody = Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=300)]


class ReviewEdit(BaseModel):
    """고칠 때 보내는 것. 감정 key 가 목록에 있는지 · 태그 걸러내기는 services/reviews.py 가 합니다."""
    body: ReviewBody
    emotion: str | None = None
    tags: list[str] = Field(default_factory=list, max_length=20)


class ReviewIn(ReviewEdit):
    """쓸 때 보내는 것: 어느 곳(kind + place_id)에 쓰는지 더합니다."""
    kind: Literal["festival", "local"]
    place_id: Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=100)]


class Review(BaseModel):
    id: int
    kind: str
    place_id: str
    body: str
    emotion: str | None
    tags: list[str]
    author: str       # 이메일 앞 두 글자 + **
    mine: bool        # 로그인해서 부른 사람의 글인지
    created_at: str
    edited: bool


class ReviewList(BaseModel):
    items: list[Review]
    next_cursor: int | None    # 다음 묶음의 cursor. 마지막 묶음이면 null
    total: int                 # 그곳 후기 전체 수(받은 묶음의 수가 아님)
    emotions: dict[str, int]   # 감정 key → 고른 후기 수
    tags: dict[str, int]       # 제주어 태그 → 붙인 후기 수


class ReviewEmotion(BaseModel):
    key: str
    emoji: str
    label: str


class ReviewTag(BaseModel):
    word: str
    meaning: str


class ReviewOptions(BaseModel):
    emotions: list[ReviewEmotion]
    tags: list[ReviewTag]
    max_length: int
    max_tags: int


class ReportResult(BaseModel):
    hidden: bool   # 이번 신고로 숨겨졌는지


# ---------------------------------------------------------------- 관리자 (docs/api.md 「관리자 주소」)
# 들어오는 값은 모양(글자 · 숫자 · 날짜)만 여기서 보고, 규칙(필수 칸 · 제주 안 좌표 …)은
# services/admin.py 가 화면에 그대로 보일 한국어 안내 문구로 검사합니다. 그래서 칸이 모두 "없어도 됨"입니다.

class AdminWhoami(BaseModel):
    email: str | None


class AdminUser(BaseModel):
    id: str
    email: str | None
    suspended: bool
    created_at: str
    review_count: int


class AdminUserPage(BaseModel):
    items: list[AdminUser]
    next_cursor: int | None
    total: int


class AdminUserPatch(BaseModel):
    suspended: bool


class AdminFestivalIn(BaseModel):
    """추가(POST) · 수정(PATCH) 같이 씀. 수정은 보낸 칸만 고칩니다."""
    kind: str | None = None
    icon: str | None = None
    name: str | None = None
    region: str | None = None
    place: str | None = None
    lat: float | None = None
    lng: float | None = None
    start_date: date | None = None
    end_date: date | None = None
    homepage: str | None = None
    summary: str | None = None
    highlights: list[str] | None = None
    tags: list[str] | None = None
    indoor: bool | None = None
    hidden: bool | None = None


class AdminFestival(BaseModel):
    id: str
    kind: str
    icon: str
    name: str
    region: str
    place: str
    lat: float
    lng: float
    start_date: str | None
    end_date: str | None
    homepage: str | None
    summary: str
    highlights: list[str]
    tags: list[str]
    indoor: bool | None = None
    source: str
    hidden: bool
    updated_at: str | None = None


class AdminFestivalPage(BaseModel):
    items: list[AdminFestival]
    next_cursor: int | None
    total: int


class AdminLocalIn(BaseModel):
    section: str | None = None
    icon: str | None = None
    name: str | None = None
    region: str | None = None
    address: str | None = None
    lat: float | None = None
    lng: float | None = None
    summary: str | None = None
    tags: list[str] | None = None
    homepage: str | None = None
    sort_key: int | None = None
    hidden: bool | None = None


class AdminLocalPlace(BaseModel):
    id: str
    section: str
    icon: str
    name: str
    region: str
    address: str
    lat: float
    lng: float
    summary: str
    tags: list[str]
    homepage: str | None
    sort_key: int
    source: str
    hidden: bool


class AdminLocalPage(BaseModel):
    items: list[AdminLocalPlace]
    next_cursor: int | None
    total: int


class AdminReview(BaseModel):
    id: int
    kind: str
    place_id: str
    place_name: str
    body: str
    emotion: str | None
    tags: list[str]
    author: str
    user_email: str | None
    hidden: bool
    report_count: int
    created_at: str


class AdminReviewPage(BaseModel):
    items: list[AdminReview]
    next_cursor: int | None
    total: int


class AdminHiddenPatch(BaseModel):
    hidden: bool


# ---------------------------------------------------------------- 관리자 AI 입력 (services/admin_ai.py)

AiOp = Literal["add", "update", "hide", "show"]
AiResource = Literal["festivals", "local"]


class AdminAiCommand(BaseModel):
    command: Annotated[str, StringConstraints(strip_whitespace=True, min_length=1, max_length=500)]


class AdminAiAction(BaseModel):
    """미리보기 한 줄. error 가 있으면 적용할 수 없습니다."""
    op: AiOp
    resource: AiResource
    id: str | None
    name: str
    fields: dict
    before: dict | None
    check: list[str]   # AI 가 채워 사람이 확인해야 할 칸
    error: str | None
    reason: str


class AdminAiPlan(BaseModel):
    status: Literal["ok", "empty", "unavailable"]
    summary: str
    actions: list[AdminAiAction]


class AdminAiApplyAction(BaseModel):
    op: AiOp
    resource: AiResource
    id: str | None = None
    fields: dict = {}


class AdminAiApplyIn(BaseModel):
    actions: list[AdminAiApplyAction] = Field(min_length=1, max_length=20)


class AdminAiResult(BaseModel):
    ok: bool
    op: AiOp
    resource: AiResource
    id: str | None
    name: str
    error: str | None


class AdminAiApplyOut(BaseModel):
    results: list[AdminAiResult]
