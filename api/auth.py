"""로그인 확인.

화면(웹·앱)이 구글 로그인으로 받은 토큰을 `Authorization: Bearer <토큰>` 으로 보내면,
서버가 Supabase 에 "이 토큰 주인이 누구냐"고 물어 사용자를 확인합니다.
화면이 보낸 사용자 ID 를 그대로 믿지 않는 것이 핵심입니다.
"""

import logging

import httpx
from fastapi import Depends, Header, HTTPException

from config import settings
from repo import get_repo
from schemas import User

log = logging.getLogger(__name__)

# 연결은 한 번만 만들어 계속 씁니다(부를 때마다 새로 만들면 매번 느려집니다).
_http = httpx.Client(timeout=5)


def verify_token(token: str) -> User | None:
    """Supabase 에 토큰을 확인받습니다. 틀리거나 만료됐으면 None."""
    if not settings.supabase_url or not token:
        return None
    try:
        response = _http.get(
            f"{settings.supabase_url}/auth/v1/user",
            headers={"apikey": settings.supabase_service_role_key, "Authorization": f"Bearer {token}"},
        )
    except httpx.HTTPError:
        return None
    if response.status_code != 200:
        return None
    data = response.json()
    if not data.get("id"):
        return None
    return User(id=data["id"], email=data.get("email"))


def get_current_user(authorization: str | None = Header(default=None)) -> User:
    """로그인이 필요한 주소에 붙이는 문지기. 통과 못 하면 401."""
    if not authorization or not authorization.lower().startswith("bearer "):
        raise HTTPException(status_code=401, detail="로그인이 필요해요.")
    user = verify_token(authorization[7:].strip())
    if user is None:
        raise HTTPException(status_code=401, detail="로그인 정보가 올바르지 않거나 만료되었어요.")
    return user


def get_optional_user(authorization: str | None = Header(default=None)) -> User | None:
    """누구나 볼 수 있지만, 로그인했으면 「내 글」을 알려 주는 주소용. 토큰이 없거나 틀리면 None (401 아님)."""
    if not authorization or not authorization.lower().startswith("bearer "):
        return None
    return verify_token(authorization[7:].strip())


def is_admin(user: User) -> bool:
    """관리자인지: 서버 환경변수 ADMIN_EMAILS 에 이메일이 있는지. (화면이 보낸 값이 아니라 토큰으로 확인한 이메일)"""
    return bool(user.email) and user.email.strip().lower() in settings.admin_emails


def get_admin_user(user: User = Depends(get_current_user)) -> User:
    """관리자 주소의 문지기. 로그인 안 했으면 401, 관리자가 아니면 403."""
    if not is_admin(user):
        raise HTTPException(status_code=403, detail="관리자만 쓸 수 있어요.")
    return user


def get_active_user(user: User = Depends(get_current_user), repo=Depends(get_repo)) -> User:
    """쓰기(후기 · 신고 · AI 질문) 주소의 문지기. 관리자가 이용 정지한 사람이면 403."""
    try:
        suspended = repo.is_suspended(user.id)
    except Exception as error:  # DB 가 꺼졌거나 표(012)가 없으면
        log.exception("이용 정지 확인 실패")
        raise HTTPException(status_code=503, detail="잠시 뒤 다시 시도해 주세요.") from error
    if suspended:
        raise HTTPException(status_code=403, detail="이용이 정지된 계정이에요. 운영자에게 문의해 주세요.")
    return user
