"""도움말 챗봇 주소. 누구나 쓸 수 있고, 질문은 저장하지 않습니다.

정해 둔 답(목차 · FAQ)은 화면에 있고, 여기는 사용자가 직접 쓴 질문만 AI 로 답합니다(services/help_bot.py).
"""

from fastapi import APIRouter, Depends

from config import settings
from schemas import HelpAnswer, HelpQuestion
from services import ai_tips as ai_service
from services import help_bot as help_service

router = APIRouter(tags=["도움말"])


def get_help_asker():
    """AI 에 묻는 함수. 테스트에서는 가짜로 바꿔 끼웁니다(진짜 Gemini 를 부르지 않게)."""
    return ai_service.ask_gemini


@router.post("/help/ask", response_model=HelpAnswer)
def ask_help(body: HelpQuestion, ask=Depends(get_help_asker)):
    return help_service.answer_question(body.question, settings.gemini_api_key, settings.gemini_model, ask)
