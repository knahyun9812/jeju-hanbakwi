"""방문 후기 주소. 보기는 누구나, 쓰기 · 고치기 · 지우기 · 신고는 로그인한 사람만.

일(검사 · 숨기기 · 모양)은 services/reviews.py 가 합니다. 여기서는 받아 넘기고, 문제를 HTTP 오류로 바꾸기만 합니다.
사용자는 get_current_user 가 확인한 user.id 만 씁니다. 요청에 사용자 ID 를 받지 않습니다.
쓰기 · 고치기 · 신고는 get_active_user 로 이용 정지된 사람을 막습니다(지우기는 허용).
"""

import logging
from typing import Literal

from fastapi import APIRouter, Depends, HTTPException, Response

from auth import get_active_user, get_current_user, get_optional_user
from deps import CURSOR, SIZE
from repo import get_repo
from schemas import ReportResult, Review, ReviewEdit, ReviewIn, ReviewList, ReviewOptions, User
from services import reviews as review_service
from services.reviews import ReviewError

router = APIRouter(tags=["후기"])
log = logging.getLogger(__name__)

DB_DOWN = "후기를 잠시 불러오지 못했어요. 잠시 뒤 다시 시도해 주세요."


def run(work):
    """서비스의 ReviewError → 그 HTTP 오류. DB 가 꺼졌거나 표(011)가 없으면 → 503.

    503 으로 따로 알려야 화면이 「후기 없음」과 「서버 문제」를 구분해 다시 시도를 보일 수 있습니다.
    """
    try:
        return work()
    except ReviewError as error:
        raise HTTPException(status_code=error.status, detail=error.message) from error
    except Exception as error:  # 연결 거부 · 시간 초과 · 표 없음(PGRST205) 등 DB 쪽 문제
        log.exception("후기 DB 오류")
        raise HTTPException(status_code=503, detail=DB_DOWN) from error


@router.get("/reviews/options", response_model=ReviewOptions)
def get_options():
    return review_service.options()


@router.get("/reviews", response_model=ReviewList)
def list_reviews(
    kind: Literal["festival", "local"],
    place_id: str,
    cursor: int = CURSOR,
    size: int = SIZE,
    user: User | None = Depends(get_optional_user),
    repo=Depends(get_repo),
):
    return run(lambda: review_service.list_reviews(repo, kind, place_id, user.id if user else None, cursor, size))


@router.post("/reviews", response_model=Review, status_code=201)
def write_review(body: ReviewIn, user: User = Depends(get_active_user), repo=Depends(get_repo)):
    return run(lambda: review_service.write_review(
        repo, user.id, user.email, body.kind, body.place_id, body.body, body.emotion, body.tags,
    ))


@router.patch("/reviews/{review_id}", response_model=Review)
def edit_review(review_id: int, body: ReviewEdit, user: User = Depends(get_active_user), repo=Depends(get_repo)):
    return run(lambda: review_service.edit_review(repo, user.id, review_id, body.body, body.emotion, body.tags))


@router.delete("/reviews/{review_id}", status_code=204)
def delete_review(review_id: int, user: User = Depends(get_current_user), repo=Depends(get_repo)):
    run(lambda: review_service.delete_review(repo, user.id, review_id))
    return Response(status_code=204)


@router.post("/reviews/{review_id}/report", response_model=ReportResult)
def report_review(review_id: int, user: User = Depends(get_active_user), repo=Depends(get_repo)):
    return run(lambda: review_service.report_review(repo, user.id, review_id))
