"""관리자만 쓰는 주소: 사용자 이용 정지 · 여행지(문화생활 · 특별한 제주) 추가 · 수정 · 숨김 · 후기 숨김.

모든 주소에 get_admin_user 를 붙입니다(아래 router 의 dependencies).
관리자인지는 서버가 정합니다 — 환경변수 ADMIN_EMAILS 에 적힌 이메일로 로그인한 사람만 통과합니다.
화면에서 관리자 메뉴를 숨기는 것은 편의일 뿐이고, 막는 일은 여기서 합니다.
일(검사 · 숨김 · 나눠 받기)은 services/admin.py 가 합니다. 여기서는 받아 넘기고 오류만 HTTP 로 바꿉니다.
"""

import logging
import uuid

from fastapi import APIRouter, Depends, HTTPException, Query

from auth import get_admin_user
from config import settings
from deps import CURSOR, SIZE
from repo import get_repo
from schemas import (
    AdminAiApplyIn, AdminAiApplyOut, AdminAiCommand, AdminAiPlan, AdminFestival, AdminFestivalIn, AdminFestivalPage, AdminHiddenPatch, AdminLocalIn, AdminLocalPage,
    AdminLocalPlace, AdminReview, AdminReviewPage, AdminUser, AdminUserPage, AdminUserPatch, AdminWhoami, User,
)
from services import admin as admin_service
from services import admin_ai as admin_ai_service
from services.admin import AdminError
from services.ai_tips import ask_gemini
from services.festival_detail import korea_today

router = APIRouter(prefix="/admin", tags=["관리자"], dependencies=[Depends(get_admin_user)])
log = logging.getLogger(__name__)

# 목록에 공통으로 받는 값
Q = Query(default=None, max_length=50, description="이름 · 이메일 · 글의 일부")
HIDDEN = Query(default=None, description="true = 숨긴 것만, false = 보이는 것만, 없으면 전부")


def run(work):
    """서비스의 AdminError → 그 HTTP 오류. DB 가 꺼졌거나 표(012)가 없으면 → 503."""
    try:
        return work()
    except AdminError as error:
        raise HTTPException(status_code=error.status, detail=error.message) from error
    except Exception as error:
        log.exception("관리자 DB 오류")
        raise HTTPException(status_code=503, detail="잠시 DB 에 닿지 못했어요. 잠시 뒤 다시 시도해 주세요.") from error


@router.get("/whoami", response_model=AdminWhoami)
def whoami(admin: User = Depends(get_admin_user)):
    return {"email": admin.email}


# ---------------------------------------------------------------- 사용자

@router.get("/users", response_model=AdminUserPage)
def list_users(q: str | None = Q, cursor: int = CURSOR, size: int = SIZE, repo=Depends(get_repo)):
    return run(lambda: admin_service.list_users(repo, q, cursor, size))


@router.patch("/users/{user_id}", response_model=AdminUser)
def set_suspended(
    user_id: uuid.UUID, body: AdminUserPatch, admin: User = Depends(get_admin_user), repo=Depends(get_repo)
):
    return run(lambda: admin_service.set_suspended(repo, admin.id, str(user_id), body.suspended))


# ---------------------------------------------------------------- 문화생활

@router.get("/festivals", response_model=AdminFestivalPage)
def list_festivals(
    q: str | None = Q, hidden: bool | None = HIDDEN, cursor: int = CURSOR, size: int = SIZE, repo=Depends(get_repo)
):
    return run(lambda: admin_service.list_places(repo, "festival", q, hidden, cursor, size))


@router.post("/festivals", response_model=AdminFestival, status_code=201)
def add_festival(body: AdminFestivalIn, repo=Depends(get_repo)):
    return run(lambda: admin_service.add_place(repo, "festival", body.model_dump()))


@router.patch("/festivals/{festival_id}", response_model=AdminFestival)
def update_festival(festival_id: str, body: AdminFestivalIn, repo=Depends(get_repo)):
    # exclude_unset: 보낸 칸만 고칩니다(보내지 않은 칸은 그대로)
    return run(lambda: admin_service.update_place(repo, "festival", festival_id, body.model_dump(exclude_unset=True)))


# ---------------------------------------------------------------- 특별한 제주

@router.get("/local", response_model=AdminLocalPage)
def list_local(
    q: str | None = Q, hidden: bool | None = HIDDEN, cursor: int = CURSOR, size: int = SIZE, repo=Depends(get_repo)
):
    return run(lambda: admin_service.list_places(repo, "local", q, hidden, cursor, size))


@router.post("/local", response_model=AdminLocalPlace, status_code=201)
def add_local(body: AdminLocalIn, repo=Depends(get_repo)):
    return run(lambda: admin_service.add_place(repo, "local", body.model_dump()))


@router.patch("/local/{place_id}", response_model=AdminLocalPlace)
def update_local(place_id: str, body: AdminLocalIn, repo=Depends(get_repo)):
    return run(lambda: admin_service.update_place(repo, "local", place_id, body.model_dump(exclude_unset=True)))


# ---------------------------------------------------------------- 후기

@router.get("/reviews", response_model=AdminReviewPage)
def list_reviews(
    q: str | None = Q, hidden: bool | None = HIDDEN, cursor: int = CURSOR, size: int = SIZE, repo=Depends(get_repo)
):
    return run(lambda: admin_service.list_reviews(repo, q, hidden, cursor, size))


@router.patch("/reviews/{review_id}", response_model=AdminReview)
def set_review_hidden(review_id: int, body: AdminHiddenPatch, repo=Depends(get_repo)):
    return run(lambda: admin_service.set_review_hidden(repo, review_id, body.hidden))


# ---------------------------------------------------------------- AI 에 시키기 (여행지만)

def get_admin_ai_asker():
    """AI 에 묻는 함수(JSON 답). 테스트에서는 가짜로 바꿔 끼웁니다(진짜 Gemini 를 부르지 않게)."""
    return ask_gemini


@router.post("/ai/plan", response_model=AdminAiPlan)
def ai_plan(body: AdminAiCommand, repo=Depends(get_repo), ask=Depends(get_admin_ai_asker)):
    # 미리보기만 만듭니다. DB 는 읽기만 하고 바꾸지 않습니다.
    return run(lambda: admin_ai_service.plan(
        repo, body.command, korea_today(), settings.gemini_api_key, settings.gemini_model, ask,
    ))


@router.post("/ai/apply", response_model=AdminAiApplyOut)
def ai_apply(body: AdminAiApplyIn, repo=Depends(get_repo)):
    return run(lambda: admin_ai_service.apply_actions(repo, [a.model_dump() for a in body.actions]))
