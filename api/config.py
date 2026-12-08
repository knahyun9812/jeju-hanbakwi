"""환경변수(.env)를 한 곳에서 읽습니다.

비밀 값은 코드에 적지 않고 api/.env 파일에 둡니다. (.env 는 git 에 올라가지 않습니다)
처음에는 .env.example 을 .env 로 복사해서 값을 채우세요.
"""

import os
from pathlib import Path

from dotenv import load_dotenv

# 어디서 실행하든 api/.env 를 읽도록 이 파일 위치를 기준으로 찾습니다.
load_dotenv(Path(__file__).parent / ".env")


def _env(name: str, default: str = "") -> str:
    return os.getenv(name, default).strip()


class Settings:
    # Supabase (DB)
    supabase_url = _env("SUPABASE_URL").rstrip("/")
    supabase_service_role_key = _env("SUPABASE_SERVICE_ROLE_KEY")

    # AI 꿀팁(Gemini). 키가 비어 있으면 AI 꿀팁만 "준비 중"으로 나오고 나머지는 그대로 동작합니다.
    gemini_api_key = _env("GEMINI_API_KEY")
    # 모델 이름은 Google 이 옛 모델을 내리면 404 가 나므로, 늘 최신을 가리키는 「-latest」 이름을 기본으로 둡니다.
    # (2026-12 에 gemini-2.5-flash 가 404 로 바뀌어 배포 서버 AI 가 멈춘 적이 있음)
    gemini_model = _env("GEMINI_MODEL", "gemini-flash-lite-latest")

    # 이 서버를 불러도 되는 화면 주소들(쉼표로 구분). 배포한 웹·앱 주소를 여기에 추가합니다.
    allowed_origins = [o.strip() for o in _env("ALLOWED_ORIGINS", "http://localhost:3000").split(",") if o.strip()]

    # 관리자 이메일(쉼표로 구분). 여기 적힌 이메일로 로그인한 사람만 /admin 주소를 씁니다. 비우면 관리자 없음.
    admin_emails = [e.strip().lower() for e in _env("ADMIN_EMAILS").split(",") if e.strip()]

    # 주소 설명서(/docs · /redoc · /openapi.json)를 보일지. 배포 서버에서는 공격자에게 "창고 지도"가 되므로 끕니다.
    # Vercel 은 배포 서버에 VERCEL=1 을 스스로 넣어 주므로 따로 설정할 것이 없습니다. 로컬에서는 그대로 켜져 있습니다.
    show_docs = not _env("VERCEL")


settings = Settings()
