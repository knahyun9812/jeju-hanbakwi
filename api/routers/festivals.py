"""제주 지역축제 · 팝업 주소 (내 주제). 누구나 볼 수 있습니다.

거르기 · 정렬은 화면이 오늘 날짜로 하므로 여기서는 전부 돌려주기만 합니다.
"""

from fastapi import APIRouter, Depends

from repo import get_repo
from schemas import FestivalList
from services import festivals as festival_service

router = APIRouter(tags=["지역축제"])


@router.get("/festivals", response_model=FestivalList)
def list_festivals(repo=Depends(get_repo)):
    items = festival_service.list_festivals(repo)
    return {"items": items, "total": len(items)}
