"""관광지 주소: 선택지, 목록(커서로 나눠 줌, docs/api.md 「목록을 나눠 받기」), 상세. 누구나 볼 수 있습니다."""

from fastapi import APIRouter, Depends, HTTPException

from constants import AREAS, CATEGORIES, THEMES
from deps import CURSOR, SIZE
from repo import get_repo
from schemas import Meta, Spot, SpotList
from services import paging

router = APIRouter(tags=["관광지"])


@router.get("/meta", response_model=Meta)
def meta():
    return {"themes": THEMES, "areas": AREAS, "categories": CATEGORIES}


@router.get("/spots", response_model=SpotList)
def list_spots(cursor: int = CURSOR, size: int = SIZE, repo=Depends(get_repo)):
    # DB 에서 그 묶음만 잘라 오므로(전체를 안 받음) 전체 개수로 다음 cursor 를 셉니다.
    items, total = repo.list_spots(start=cursor, size=size)
    return {"items": items, "total": total, "next_cursor": paging.next_cursor(cursor, size, total)}


@router.get("/spots/{spot_id}", response_model=Spot)
def get_spot(spot_id: int, repo=Depends(get_repo)):
    spot = repo.get_spot(spot_id)
    if spot is None:
        raise HTTPException(status_code=404, detail="관광지를 찾을 수 없습니다.")
    return spot
