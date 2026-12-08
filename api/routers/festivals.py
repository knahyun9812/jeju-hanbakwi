"""제주 문화생활(축제 · 팝업 · 전시 · 공연) 주소 (내 주제). 누구나 볼 수 있습니다.

목록은 나눠 줍니다(docs/api.md 「목록을 나눠 받기」). 거르기 · 정렬은 services/festivals.py 가 오늘(한국 날짜)로 합니다.
지도 · 칸마다 개수처럼 전체가 필요한 화면은 /festivals/all 을 씁니다.
상세는 공식 정보 표 · 데이터 꿀팁(services/festival_detail.py), AI 꿀팁은 따로(services/ai_tips.py).
AI 꿀팁을 따로 둔 까닭: AI 는 몇 초 걸려서, 상세 화면은 먼저 보여 주고 꿀팁은 뒤이어 채웁니다.
"""

from typing import Literal

from fastapi import APIRouter, Depends, HTTPException, Query

from config import settings
from deps import CURSOR, SIZE
from repo import get_repo
from schemas import AiTips, FestivalDetail, FestivalList, FestivalPage
from services import ai_tips as ai_service
from services import festival_detail as detail_service
from services import festivals as festival_service
from services import paging

router = APIRouter(tags=["지역축제"])


Genre = Literal["art", "music", "film", "festival", "hobby", "space", "nature", "heritage", "popup"]


@router.get("/festivals", response_model=FestivalPage)
def list_festivals(
    genre: Genre | None = None,
    tag: str | None = Query(default=None, max_length=20),
    region: Literal["제주시", "서귀포시"] | None = None,
    q: str | None = Query(default=None, max_length=50, description="이름 · 장소 · 즐길 거리의 일부"),
    month: int | None = Query(default=None, ge=1, le=12),
    when: str | None = Query(default=None, pattern=r"^(today|weekend|\d{4}-\d{2}-\d{2})$"),
    indoor: bool = False,
    status: Literal["now", "soon", "past"] | None = None,
    cursor: int = CURSOR,
    size: int = SIZE,
    repo=Depends(get_repo),
):
    filters = {"genre": genre, "tag": tag, "region": region, "q": q, "month": month, "when": when, "indoor": indoor, "status": status}
    today = detail_service.korea_today()
    everything = festival_service.list_festivals(repo)
    found = festival_service.search_festivals(repo, filters, today, everything)
    counts = festival_service.count_by_status(everything, filters, today)
    return {**paging.slice_page(found, cursor, size), "counts": counts}


# /festivals/{festival_id} 보다 먼저 적어야 "all" 이 id 로 잡히지 않습니다.
@router.get("/festivals/all", response_model=FestivalList)
def list_all_festivals(repo=Depends(get_repo)):
    items = festival_service.list_festivals(repo)
    return {"items": items, "total": len(items)}


def _detail_or_404(repo, festival_id: str) -> dict:
    detail = detail_service.get_detail(repo, festival_id, detail_service.korea_today())
    if detail is None:
        raise HTTPException(status_code=404, detail="그런 행사가 없어요")
    return detail


@router.get("/festivals/{festival_id}", response_model=FestivalDetail)
def get_festival(festival_id: str, repo=Depends(get_repo)):
    return _detail_or_404(repo, festival_id)


def get_ai_asker():
    """AI 에 묻는 함수. 테스트에서는 가짜로 바꿔 끼웁니다(진짜 Gemini 를 부르지 않게)."""
    return ai_service.ask_gemini


@router.get("/festivals/{festival_id}/ai-tips", response_model=AiTips)
def get_ai_tips(festival_id: str, repo=Depends(get_repo), ask=Depends(get_ai_asker)):
    detail = _detail_or_404(repo, festival_id)
    return ai_service.get_ai_tips(repo, detail, settings.gemini_api_key, settings.gemini_model, ask=ask)
