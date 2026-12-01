"""제주 문화생활(축제 · 팝업 · 전시 · 공연) 주소 (내 주제). 누구나 볼 수 있습니다.

목록의 거르기 · 정렬은 화면이 오늘 날짜로 하므로 여기서는 전부 돌려주기만 합니다.
상세는 공식 정보 표 · 데이터 꿀팁(services/festival_detail.py), AI 꿀팁은 따로(services/ai_tips.py).
AI 꿀팁을 따로 둔 까닭: AI 는 몇 초 걸려서, 상세 화면은 먼저 보여 주고 꿀팁은 뒤이어 채웁니다.
"""

from fastapi import APIRouter, Depends, HTTPException

from config import settings
from repo import get_repo
from schemas import AiTips, FestivalDetail, FestivalList
from services import ai_tips as ai_service
from services import festival_detail as detail_service
from services import festivals as festival_service

router = APIRouter(tags=["지역축제"])


@router.get("/festivals", response_model=FestivalList)
def list_festivals(repo=Depends(get_repo)):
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
