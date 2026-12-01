"""AI 꿀팁: 행사의 공식 정보만 Gemini 에 주고 "방문 전에 알면 좋은 팁" 3개를 받습니다.

- 방문 후기가 아닙니다. 화면에 "AI 가 공식 정보로 만든 참고용 팁"이라고 표시합니다.
- 행사마다 한 번만 만들고 DB(festival_ai_tips)에 저장해 둡니다. 다음부터는 저장한 것을 돌려줍니다.
- 키가 없거나 AI 가 실패하면 status="unavailable" 로 빈 목록을 돌려줍니다(화면은 안내만 보여 줌).
"""

import json

import httpx

GEMINI_URL = "https://generativelanguage.googleapis.com/v1beta/models/{model}:generateContent"
TIMEOUT = 20  # 초. 배포 서버(Vercel 함수)의 응답 시간 제한 안에 끝내려고 짧게 둡니다
MAX_TIPS = 3
MAX_LEN = 90  # 한 줄이 너무 길면 화면이 지저분해져 자릅니다


def build_prompt(detail: dict) -> str:
    facts = "\n".join(f"- {item['label']}: {item['value']}" for item in detail["info"])
    venue = detail.get("venue")
    if venue:
        facts += f"\n- 장소 안내: {venue['address']} / " + " / ".join(venue["notes"])
    return (
        "너는 제주 문화생활 안내 도우미야. 아래 '공식 정보'만 근거로, 이 행사에 가려는 사람에게 "
        f"방문 전에 알면 좋은 꿀팁 {MAX_TIPS}개를 한국어 존댓말로 써 줘.\n"
        "규칙: 각 팁은 한 문장, 60자 안팎. 공식 정보에 없는 날짜 · 가격 · 시간 · 주차 · 후기 · 수상 같은 사실은 지어내지 마. "
        "확실하지 않으면 '공식 안내에서 확인하세요'처럼 말해. 일반적인 관람 예절이나 준비물 조언은 괜찮아.\n"
        'JSON 문자열 배열로만 답해. 예: ["팁1", "팁2", "팁3"]\n\n'
        f"행사: {detail['name']} ({detail['kind']})\n공식 정보:\n{facts}"
    )


def parse_tips(text: str) -> list[str]:
    """AI 답(JSON 배열 글자) → 팁 목록. 모양이 이상하면 빈 목록."""
    try:
        data = json.loads(text)
    except (json.JSONDecodeError, TypeError):
        return []
    if not isinstance(data, list):
        return []
    tips = [" ".join(str(t).split())[:MAX_LEN] for t in data if isinstance(t, str) and t.strip()]
    return tips[:MAX_TIPS]


def ask_gemini(prompt: str, api_key: str, model: str) -> str:
    """Gemini 에 묻고 답 글자를 돌려줍니다. 실패하면 예외."""
    response = httpx.post(
        GEMINI_URL.format(model=model),
        headers={"x-goog-api-key": api_key},
        json={
            "contents": [{"parts": [{"text": prompt}]}],
            "generationConfig": {"responseMimeType": "application/json", "temperature": 0.4},
        },
        timeout=TIMEOUT,
    )
    response.raise_for_status()
    return response.json()["candidates"][0]["content"]["parts"][0]["text"]


def get_ai_tips(repo, detail: dict, api_key: str, model: str, ask=ask_gemini) -> dict:
    """저장해 둔 것이 있으면 그것을, 없으면 AI 에 물어 저장한 뒤 돌려줍니다. ask 는 테스트에서 가짜로 바꿉니다."""
    saved = repo.get_ai_tips(detail["id"])
    if saved and saved.get("tips"):
        return {"tips": list(saved["tips"]), "status": "cached", "model": saved.get("model") or ""}
    if not api_key:
        return {"tips": [], "status": "unavailable", "model": ""}
    try:
        tips = parse_tips(ask(build_prompt(detail), api_key, model))
    except Exception:  # noqa: BLE001 — AI 가 멈추거나 오류여도 상세 화면은 그대로 보여야 합니다
        tips = []
    if not tips:
        return {"tips": [], "status": "unavailable", "model": model}
    repo.save_ai_tips(detail["id"], tips, model)
    return {"tips": tips, "status": "ok", "model": model}
