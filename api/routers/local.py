"""특별한 제주(오일장 · 오름 · 해수욕장 · 올레길 · 향토음식 · 신화와 박물관) 주소. 누구나 볼 수 있습니다.

모양 바꾸기 · 다음 장날 계산 · 거르기 · 정렬은 services/local_places.py 가 합니다. 여기서는 받아 넘기고 돌려주기만 합니다.
목록은 나눠 줍니다(docs/api.md 「목록을 나눠 받기」). 칸마다 개수처럼 전체가 필요한 화면은 /local/all 을 씁니다.
"""

from datetime import date
from typing import Literal

from fastapi import APIRouter, Depends, HTTPException, Query

from deps import CURSOR, SIZE
from repo import get_repo
from schemas import LocalPlace, LocalPlaceList, LocalPlacePage
from services import local_places as local_service
from services import paging
from services.festival_detail import korea_today

router = APIRouter(tags=["특별한 제주"])

Section = Literal["market", "oreum", "beach", "olle", "food", "myth"]


@router.get("/local", response_model=LocalPlacePage)
def list_local(
    section: Section | None = None,
    filter: str | None = Query(default=None, max_length=20, description="칸 안의 거르개(docs/api.md)"),
    q: str | None = Query(default=None, max_length=50, description="이름 · 소개 · 주소의 일부"),
    cursor: int = CURSOR,
    size: int = SIZE,
    repo=Depends(get_repo),
):
    today = date.fromisoformat(korea_today())
    try:
        found = local_service.search_local_places(repo, today, section, filter, q)
    except local_service.LocalFilterError as error:
        raise HTTPException(status_code=422, detail=str(error)) from error
    return paging.slice_page(found, cursor, size)


# /local/{place_id} 보다 먼저 적어야 "all" 이 id 로 잡히지 않습니다.
@router.get("/local/all", response_model=LocalPlaceList)
def list_all_local(repo=Depends(get_repo)):
    items = local_service.list_local_places(repo, date.fromisoformat(korea_today()))
    return {"items": items, "total": len(items)}


@router.get("/local/{place_id}", response_model=LocalPlace)
def get_local(place_id: str, repo=Depends(get_repo)):
    place = local_service.get_local_place(repo, place_id, date.fromisoformat(korea_today()))
    if place is None:
        raise HTTPException(status_code=404, detail="그런 곳이 없어요")
    return place
