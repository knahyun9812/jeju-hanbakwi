"""특별한 제주(오일장 · 오름 · 해수욕장 · 올레길 · 향토음식 · 신화와 박물관) 주소. 누구나 볼 수 있습니다.

모양 바꾸기 · 다음 장날 계산은 services/local_places.py 가 합니다. 여기서는 받아 넘기고 돌려주기만 합니다.
"""

from datetime import date
from typing import Literal

from fastapi import APIRouter, Depends, HTTPException

from repo import get_repo
from schemas import LocalPlace, LocalPlaceList
from services import local_places as local_service
from services.festival_detail import korea_today

router = APIRouter(tags=["특별한 제주"])

Section = Literal["market", "oreum", "beach", "olle", "food", "myth"]


@router.get("/local", response_model=LocalPlaceList)
def list_local(section: Section | None = None, repo=Depends(get_repo)):
    items = local_service.list_local_places(repo, date.fromisoformat(korea_today()), section)
    return {"items": items, "total": len(items)}


@router.get("/local/{place_id}", response_model=LocalPlace)
def get_local(place_id: str, repo=Depends(get_repo)):
    place = local_service.get_local_place(repo, place_id, date.fromisoformat(korea_today()))
    if place is None:
        raise HTTPException(status_code=404, detail="그런 곳이 없어요")
    return place
