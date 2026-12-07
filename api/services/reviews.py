"""방문 후기: 짧은 글 + 감정 이모지 하나 + 제주어 태그. (주소는 routers/reviews.py, DB 는 repo.py)

여기서 정하는 것: 감정 · 태그 걸러내기, 금칙어, 한 사람 한 곳 하나, 신고가 쌓이면 숨기기, 화면에 줄 모양.
「다녀온 곳에만 쓰기」는 다녀온 기록이 기기에만 있어 화면이 막습니다. 서버는 로그인만 확인합니다.
"""

from collections import Counter

from constants import REVIEW_BANNED_WORDS, REVIEW_EMOTIONS, REVIEW_MAX_LENGTH, REVIEW_MAX_TAGS, REVIEW_TAGS
from services.paging import DEFAULT_SIZE, slice_page

EMOTION_KEYS = {e["key"] for e in REVIEW_EMOTIONS}
TAG_WORDS = [t["word"] for t in REVIEW_TAGS]
HIDE_AFTER_REPORTS = 3   # 서로 다른 3명이 신고하면 숨깁니다 (한두 명의 장난 신고로는 숨지 않게)
LIST_LIMIT = 1000   # 감정 · 태그를 셀 때 받는 최대 수(한 곳의 후기는 이보다 훨씬 적음). 화면에는 묶음으로 나눠 줌


class ReviewError(Exception):
    """주소가 그대로 HTTP 오류로 바꿔 돌려줄 문제. (status, 화면에 보일 문구)"""

    def __init__(self, status: int, message: str):
        super().__init__(message)
        self.status = status
        self.message = message


def options() -> dict:
    return {"emotions": REVIEW_EMOTIONS, "tags": REVIEW_TAGS, "max_length": REVIEW_MAX_LENGTH, "max_tags": REVIEW_MAX_TAGS}


def author_name(email: str | None) -> str:
    """이메일 앞 두 글자 + ** . 이메일 전체는 저장하지도 보여 주지도 않습니다."""
    name = (email or "").split("@")[0]
    return (name[:2] or "익명") + "**"


def clean_tags(tags: list[str]) -> list[str]:
    """목록에 있는 말만, 겹치면 하나로, 정해 둔 개수까지. 모르는 말은 오류 대신 조용히 버립니다."""
    picked = []
    for tag in tags:
        word = tag.strip()
        if word in TAG_WORDS and word not in picked:
            picked.append(word)
    return picked[:REVIEW_MAX_TAGS]


def has_banned_word(text: str) -> bool:
    """빈칸을 빼고 봅니다(「시 발」처럼 띄어 써서 피하는 것을 막으려고)."""
    squeezed = "".join(text.split()).lower()
    return any(word in squeezed for word in REVIEW_BANNED_WORDS)


def check_content(body: str, emotion: str | None, tags: list[str]) -> dict:
    """쓰기 · 고치기가 함께 쓰는 검사. → DB 에 넣을 값"""
    if emotion is not None and emotion not in EMOTION_KEYS:
        raise ReviewError(422, "고를 수 없는 감정이에요.")
    if has_banned_word(body):
        raise ReviewError(400, "고운 말로 다시 써 주세요.")
    return {"body": body, "emotion": emotion, "tags": clean_tags(tags)}


def to_review(row: dict, user_id: str | None) -> dict:
    """DB 한 줄 → 화면 모양(docs/api.md 의 Review). user_id 는 숨기고 mine 만 알려 줍니다."""
    return {
        "id": row["id"],
        "kind": row["kind"],
        "place_id": row["place_id"],
        "body": row["body"],
        "emotion": row.get("emotion"),
        "tags": row.get("tags") or [],
        "author": row.get("author") or "익명**",
        "mine": user_id is not None and row["user_id"] == user_id,
        "created_at": str(row["created_at"]),
        "edited": str(row.get("updated_at") or row["created_at"]) != str(row["created_at"]),
    }


def place_exists(repo, kind: str, place_id: str) -> bool:
    if kind == "festival":
        return repo.get_festival(place_id) is not None
    return repo.get_local_place(place_id) is not None


def list_reviews(repo, kind: str, place_id: str, user_id: str | None, cursor: int = 0, size: int = DEFAULT_SIZE) -> dict:
    """한 묶음의 후기 + 그곳 후기 전체로 센 감정 · 태그 수. 한 곳의 후기는 많지 않아 전부 받아 세고 자릅니다."""
    rows = repo.list_reviews(kind, place_id, LIST_LIMIT)   # 최신 순 → id 큰 순 (늘 같은 순서)
    # 내 글은 맨 앞에. 나눠 받으면 내 글이 둘째 묶음에 있을 수 있는데, 화면은 첫 묶음에서 내 글을 찾아 「고치기」를 그립니다.
    # sorted 는 같은 값끼리 원래 순서를 지키므로 나머지는 최신 순 그대로입니다.
    rows = sorted(rows, key=lambda r: not (user_id and r["user_id"] == user_id))
    emotions = Counter(r["emotion"] for r in rows if r.get("emotion"))
    tags = Counter(t for r in rows for t in (r.get("tags") or []))
    page = slice_page(rows, cursor, size)
    return {
        **page,
        "items": [to_review(r, user_id) for r in page["items"]],
        "emotions": dict(emotions),
        "tags": dict(tags),
    }


def write_review(repo, user_id: str, email: str | None, kind: str, place_id: str,
                 body: str, emotion: str | None, tags: list[str]) -> dict:
    if not place_exists(repo, kind, place_id):
        raise ReviewError(404, "그런 곳이 없어요.")
    content = check_content(body, emotion, tags)
    if repo.find_my_review(user_id, kind, place_id):
        raise ReviewError(409, "이미 이곳에 후기를 남겼어요. 남긴 후기를 고쳐 주세요.")
    row = repo.add_review(
        {"user_id": user_id, "kind": kind, "place_id": place_id, "author": author_name(email), **content}
    )
    return to_review(row, user_id)


def edit_review(repo, user_id: str, review_id: int, body: str, emotion: str | None, tags: list[str]) -> dict:
    content = check_content(body, emotion, tags)
    row = repo.update_my_review(user_id, review_id, content)
    if row is None:
        raise ReviewError(404, "고칠 수 있는 후기가 없어요.")
    return to_review(row, user_id)


def delete_review(repo, user_id: str, review_id: int) -> None:
    if not repo.delete_my_review(user_id, review_id):
        raise ReviewError(404, "지울 수 있는 후기가 없어요.")


def report_review(repo, user_id: str, review_id: int) -> dict:
    row = repo.get_review(review_id)
    if row is None or row.get("hidden"):
        raise ReviewError(404, "그런 후기가 없어요.")
    if row["user_id"] == user_id:
        raise ReviewError(400, "내 후기는 신고할 수 없어요.")
    reporters = repo.add_review_report(review_id, user_id)
    if reporters >= HIDE_AFTER_REPORTS:
        repo.hide_review(review_id)
        return {"hidden": True}
    return {"hidden": False}
