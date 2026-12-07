"""도움말 챗봇 주소. 로그인한 사람만 쓰고, 질문과 본인 키는 저장하지 않습니다.

정해 둔 답(목차 · FAQ)은 화면에 있고, 여기는 사용자가 직접 쓴 질문만 AI 로 답합니다(services/help_bot.py).
로그인을 받는 까닭: 서버 키(우리 돈)를 아무나 마구 부르지 못하게, 사용자마다 하루 3번으로 세려고.
"""

from fastapi import APIRouter, Depends, Header

from auth import get_active_user, get_current_user
from config import settings
from repo import get_repo
from schemas import HelpAnswer, HelpQuestion, HelpUsage, User
from services import help_bot as help_service
from services.festival_detail import korea_today

router = APIRouter(tags=["도움말"])


def get_help_asker():
    """AI 에 묻는 함수(Google 검색 근거 켬). 테스트에서는 가짜로 바꿔 끼웁니다(진짜 Gemini 를 부르지 않게)."""
    return help_service.ask_gemini_search


@router.post("/help/ask", response_model=HelpAnswer)
def ask_help(
    body: HelpQuestion,
    user: User = Depends(get_active_user),   # 이용 정지된 사람은 403
    repo=Depends(get_repo),
    ask=Depends(get_help_asker),
    x_gemini_key: str | None = Header(default=None),  # 본인 키. 이 요청에만 쓰고 저장 · 기록하지 않음
):
    return help_service.ask_help(
        repo, user.id, body.question, korea_today(),
        settings.gemini_api_key, (x_gemini_key or "").strip(), settings.gemini_model, ask,
    )


@router.get("/help/usage", response_model=HelpUsage)
def get_help_usage(user: User = Depends(get_current_user), repo=Depends(get_repo)):
    return {"free_limit": help_service.FREE_PER_DAY, "free_left": help_service.free_left(repo, user.id, korea_today())}
