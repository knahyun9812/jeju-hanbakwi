"""관리자 일: 값 검사 · 나눠 받기 · 숨김 · 이용 정지. (주소는 routers/admin.py, DB 는 repo.py)

지우는 일은 일부러 없습니다. 여행지 · 후기는 숨기고, 사용자는 정지합니다. 모두 되돌릴 수 있습니다.
검사 문구는 화면에 그대로 보이므로 고객이 읽고 바로 고칠 수 있게 씁니다.
"""

import uuid
from datetime import date

from services.paging import next_cursor

# 제주도(우도 · 마라도 포함)를 넉넉히 감싸는 네모. 이 밖이면 잘못 넣은 좌표로 봅니다.
JEJU_LAT = (33.0, 33.7)
JEJU_LNG = (126.0, 127.0)
REGIONS = ("제주시", "서귀포시")
FESTIVAL_KINDS = ("festival", "popup", "exhibition", "performance", "sport", "space")
LOCAL_SECTIONS = ("market", "oreum", "beach", "olle", "food", "myth")

# 관리자 화면이 다루는 칸. 이 밖의 칸(사진 · extra 등)은 건드리지 않습니다.
FESTIVAL_DEFAULTS = {
    "kind": None, "icon": None, "name": None, "region": None, "place": "", "lat": None, "lng": None,
    "start_date": None, "end_date": None, "homepage": None, "summary": "", "highlights": [], "tags": [],
    "indoor": None, "hidden": False,
}
LOCAL_DEFAULTS = {
    "section": None, "icon": None, "name": None, "region": None, "address": "", "lat": None, "lng": None,
    "summary": "", "tags": [], "homepage": None, "sort_key": 0, "hidden": False,
}
# 수정 때 null 로 비워도 되는 칸 (나머지를 null 로 보내면 422)
FESTIVAL_NULLABLE = {"start_date", "end_date", "homepage", "indoor"}
LOCAL_NULLABLE = {"homepage"}

TABLES = {"festival": "festivals", "local": "local_places"}


class AdminError(Exception):
    """주소가 그대로 HTTP 오류로 바꿔 돌려줄 문제. (status, 화면에 보일 문구)"""

    def __init__(self, status: int, message: str):
        super().__init__(message)
        self.status = status
        self.message = message


# ---------------------------------------------------------------- 나눠 받기

def page(rows: list[dict], total: int, offset: int, size: int) -> dict:
    """offset 부터 size 개를 받은 뒤, 다음 묶음이 있으면 next_cursor 에 다음 시작 번호를 줍니다."""
    return {"items": rows, "next_cursor": next_cursor(offset, size, total), "total": total}


# ---------------------------------------------------------------- 값 검사

def clean_text(value):
    return value.strip() if isinstance(value, str) else value


def check_common(row: dict) -> None:
    """문화생활 · 특별한 제주가 같이 쓰는 검사."""
    name = clean_text(row.get("name")) or ""
    if not name or len(name) > 100:
        raise AdminError(422, "이름을 적어 주세요.")
    lat, lng = row.get("lat"), row.get("lng")
    if lat is None or lng is None or not (JEJU_LAT[0] <= lat <= JEJU_LAT[1] and JEJU_LNG[0] <= lng <= JEJU_LNG[1]):
        raise AdminError(422, "제주 안의 좌표를 넣어 주세요.")
    if row.get("region") not in REGIONS:
        raise AdminError(422, "지역은 제주시 · 서귀포시 중에서 골라 주세요.")
    icon = clean_text(row.get("icon")) or ""
    if not icon or len(icon) > 30:
        raise AdminError(422, "그림 이름을 적어 주세요.")
    homepage = row.get("homepage")
    if homepage and not homepage.startswith(("http://", "https://")):
        raise AdminError(422, "누리집 주소는 http:// 또는 https:// 로 시작해야 해요.")


def check_festival(row: dict) -> None:
    if row.get("kind") not in FESTIVAL_KINDS:
        raise AdminError(422, "종류를 목록에서 골라 주세요.")
    check_common(row)
    start, end = row.get("start_date"), row.get("end_date")
    if row["kind"] != "space":   # 문화공간은 늘 열려 있어 기간이 없습니다
        if not start or not end:
            raise AdminError(422, "시작일과 종료일을 넣어 주세요.")
    if start and end and date.fromisoformat(str(end)) < date.fromisoformat(str(start)):
        raise AdminError(422, "종료일이 시작일보다 빠를 수 없어요.")


def check_local(row: dict) -> None:
    if row.get("section") not in LOCAL_SECTIONS:
        raise AdminError(422, "칸을 목록에서 골라 주세요.")
    check_common(row)


CHECKS = {"festival": check_festival, "local": check_local}
DEFAULTS = {"festival": FESTIVAL_DEFAULTS, "local": LOCAL_DEFAULTS}
NULLABLE = {"festival": FESTIVAL_NULLABLE, "local": LOCAL_NULLABLE}


def tidy(fields: dict) -> dict:
    """앞뒤 빈칸 빼기, 빈 누리집은 null, 날짜는 글자로(DB 에 그대로 넣게)."""
    tidy_fields = {}
    for key, value in fields.items():
        value = clean_text(value)
        if key == "homepage" and value == "":
            value = None
        if isinstance(value, date):
            value = value.isoformat()
        if isinstance(value, list):
            value = [v.strip() for v in value if isinstance(v, str) and v.strip()]
        tidy_fields[key] = value
    return tidy_fields


# ---------------------------------------------------------------- 여행지 (kind: festival · local)

def list_places(repo, kind: str, q: str | None, hidden: bool | None, offset: int, size: int) -> dict:
    rows, total = repo.admin_list_places(TABLES[kind], clean_text(q) or None, hidden, offset, size)
    return page(rows, total, offset, size)


def add_place(repo, kind: str, fields: dict, source: str = "직접 입력") -> dict:
    """필수 칸을 모두 검사한 뒤 추가합니다. id 는 서버가 정합니다(주소에 쓰이므로 겹치지 않게).

    source: 누가 넣었는지(직접 입력 · AI 입력). 나중에 AI 가 넣은 곳만 골라 다시 확인할 수 있게 남깁니다.
    """
    row = {**DEFAULTS[kind], **{k: v for k, v in tidy(fields).items() if v is not None}}
    CHECKS[kind](row)
    row.update({"id": f"admin-{uuid.uuid4().hex[:8]}", "source": source})
    return repo.add_place(TABLES[kind], row)


def update_place(repo, kind: str, place_id: str, fields: dict) -> dict:
    """보낸 칸만 고칩니다. 검사는 원래 값과 합친 모양으로 합니다(예: 종료일만 바꿔도 시작일과 비교)."""
    changes = tidy(fields)
    if not changes:
        raise AdminError(400, "고칠 내용이 없어요.")
    if any(value is None for key, value in changes.items() if key not in NULLABLE[kind]):
        raise AdminError(422, "빈 값으로는 고칠 수 없어요.")
    current = repo.admin_get_place(TABLES[kind], place_id)
    if current is None:
        raise AdminError(404, "그런 곳이 없어요.")
    CHECKS[kind]({**current, **changes})
    return repo.update_place(TABLES[kind], place_id, changes)


# ---------------------------------------------------------------- 사용자

def list_users(repo, q: str | None, offset: int, size: int) -> dict:
    rows, total = repo.admin_list_users(clean_text(q) or None, offset, size)
    return page([to_user(r) for r in rows], total, offset, size)


def to_user(row: dict) -> dict:
    return {**row, "id": str(row["id"]), "created_at": str(row["created_at"])}


def set_suspended(repo, admin_id: str, user_id: str, suspended: bool) -> dict:
    # 관리자가 자기 자신을 정지하면 풀어 줄 사람이 없을 수 있어 막습니다.
    if suspended and user_id == admin_id:
        raise AdminError(400, "자기 자신은 정지할 수 없어요.")
    row = repo.set_suspended(user_id, suspended)
    if row is None:
        raise AdminError(404, "그런 사용자가 없어요.")
    return to_user(row)


# ---------------------------------------------------------------- 후기

def to_review(row: dict) -> dict:
    return {**row, "tags": row.get("tags") or [], "created_at": str(row["created_at"])}


def list_reviews(repo, q: str | None, hidden: bool | None, offset: int, size: int) -> dict:
    rows, total = repo.admin_list_reviews(clean_text(q) or None, hidden, offset, size)
    return page([to_review(r) for r in rows], total, offset, size)


def set_review_hidden(repo, review_id: int, hidden: bool) -> dict:
    if not repo.set_review_hidden(review_id, hidden):
        raise AdminError(404, "그런 후기가 없어요.")
    if not hidden:
        # 신고 기록을 남겨 두면 한 명만 더 신고해도 바로 다시 숨겨지므로, 관리자가 괜찮다고 본 때 지웁니다.
        repo.clear_review_reports(review_id)
    return to_review(repo.admin_get_review(review_id))
