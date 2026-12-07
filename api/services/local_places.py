"""특별한 제주(오일장 · 오름 · 해수욕장 · 올레길 · 향토음식 · 신화와 박물관): DB 행 → 화면 모양(docs/api.md 의 LocalPlace).

칸마다 다른 값은 DB 의 extra(jsonb) 한 칸에 있어서, 여기서 꺼내 같은 이름의 필드로 펼칩니다.
"다음 장날"은 날마다 바뀌므로 저장하지 않고 여기서 오늘 날짜로 계산합니다.
"""

import re
from datetime import date, timedelta

# 화면 칩 순서와 같습니다. 칸을 더하면 여기에 한 줄 더하고 009 마이그레이션의 check 도 고칩니다.
SECTIONS = ["market", "oreum", "beach", "olle", "food", "myth"]


def is_market_day(day: date, market_days: list[int]) -> bool:
    """날짜 끝자리(0 은 10)가 장날 목록에 있으면 장날. 2 · 7 장 → 2 · 7 · 12 · 17 · 22 · 27일, 1 · 6 장은 31일도."""
    last = day.day % 10 or 10
    return last in market_days


def next_market_day(market_days: list[int], today: date) -> str | None:
    """오늘(장날이면 오늘)부터 가장 가까운 장날. 장날이 없으면 None"""
    if not market_days:
        return None
    for ahead in range(11):  # 끝자리가 한 바퀴 도는 데 길어야 10일 (31일 → 1일 같은 달 넘김 포함)
        day = today + timedelta(days=ahead)
        if is_market_day(day, market_days):
            return day.isoformat()
    return None


def to_local_place(row: dict, today: date) -> dict:
    extra = row.get("extra") or {}
    market_days = extra.get("market_days")
    return {
        "id": row["id"],
        "section": row["section"],
        "icon": row["icon"],
        "name": row["name"],
        "region": row["region"],
        "address": row.get("address") or "",
        "lat": row["lat"],
        "lng": row["lng"],
        "summary": row.get("summary") or "",
        "tags": list(row.get("tags") or []),
        "info": extra.get("info") or [],
        "homepage": row.get("homepage"),
        "source": row.get("source") or "공공데이터",
        "market_days": market_days,
        "next_market_day": next_market_day(market_days, today) if market_days else None,
        "course": extra.get("course"),
        "oreum": extra.get("oreum"),
        "beach": extra.get("beach"),
        "menus": extra.get("menus"),
    }


def list_local_places(repo, today: date, section: str | None = None) -> list[dict]:
    rows = repo.list_local_places(section)
    # 칸 순서 → (DB 가 준) 칸 안 순서. sorted 는 같은 칸끼리 원래 순서를 지킵니다.
    rows = sorted(rows, key=lambda r: SECTIONS.index(r["section"]))
    return [to_local_place(r, today) for r in rows]


def get_local_place(repo, place_id: str, today: date) -> dict | None:
    row = repo.get_local_place(place_id)
    return to_local_place(row, today) if row else None


# ---------------------------------------------------------------- 칸 안의 거르개 (GET /local?filter=)
# 예전에는 화면(web lib/localPlaces.ts 의 SECTION_FILTERS)이 하던 일입니다. 나눠 받으려면 서버가 걸러야 해서 옮겼습니다.

# 향토음식 메뉴 묶음. 국은 "고기국수"까지 걸리지 않게 「국」 뒤에 「수」가 오지 않는 것만
MENU_GROUPS = {"갈치": r"갈치", "고등어": r"고등어", "국": r"국(?!수)", "물회": r"물회", "고기": r"고기|돼지"}


def _menu(pattern: str):
    return lambda p: any(re.search(pattern, menu) for menu in (p.get("menus") or []))


def _tag(tag: str):
    return lambda p: tag in p["tags"]


def _effort(effort: str):
    return lambda p: (p.get("oreum") or {}).get("effort") == effort


SECTION_FILTERS = {
    "market": {},
    "oreum": {effort: _effort(effort) for effort in ("가볍게", "보통", "땀 좀 나요")},
    "beach": {"quiet": lambda p: (p.get("beach") or {}).get("crowd") == "한적해요"},
    "olle": {
        "short": lambda p: p.get("course") is not None and p["course"].get("distance_km", 99) <= 10,
        "island": lambda p: (p.get("course") or {}).get("island") is True,
    },
    "food": {label: _menu(pattern) for label, pattern in MENU_GROUPS.items()},
    "myth": {tag: _tag(tag) for tag in ("신화", "해녀", "4·3", "무료")},
}


class LocalFilterError(ValueError):
    """그 칸에 없는 거르개 → 주소가 422 로 바꿉니다."""


def search_local_places(repo, today: date, section: str | None, filter_key: str | None, q: str | None) -> list[dict]:
    """조건에 맞는 곳을 늘 같은 순서로 전부. 칸 순서 → (DB 의) 칸 안 순서 → 이름 → id.
    오일장은 다음 장날이 가까운 순(오늘 서는 장이 맨 위) → 이름 → id. 나눠 주기는 services/paging.py"""
    match = None
    if filter_key is not None:
        match = SECTION_FILTERS.get(section or "", {}).get(filter_key)
        if match is None:
            raise LocalFilterError("그 칸에 없는 거르개예요.")
    rows = repo.list_local_places(section)
    order = {row["id"]: index for index, row in enumerate(rows)}   # DB 가 준 칸 안 순서(sort_key → 이름)
    places = [to_local_place(r, today) for r in rows if r["section"] in SECTIONS]
    keyword = (q or "").strip()
    if keyword:
        places = [p for p in places if keyword in " ".join([p["name"], p["summary"], p["address"]])]
    if match:
        places = [p for p in places if match(p)]

    def key(p: dict) -> tuple:
        if p["section"] == "market":
            within = (p["next_market_day"] or "9999", 0)
        else:
            within = ("", order[p["id"]])
        return (SECTIONS.index(p["section"]), *within, p["name"], p["id"])

    return sorted(places, key=key)
