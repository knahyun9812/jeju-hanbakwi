"""제주 문화생활(축제 · 팝업 · 전시 · 공연): DB 행(row) → 화면이 쓰는 모양(docs/api.md 의 Festival)으로 바꾸는 일.

DB 에는 시작일 · 종료일만 저장하고, "몇 월에 열리는지"는 여기서 계산합니다(같은 정보를 두 번 적지 않기).
네 분야는 kind 한 칸으로 나뉩니다.
  festival · sport               → 기간을 last_held(공공데이터의 올해 개최 기간)로. 해마다 다시 열림
  popup · exhibition · performance → 기간을 dates(열리는 기간)로, tags 맨 앞에 분야 이름("팝업" · "전시" · "공연")
  space(문화공간: 서점 · 도서관 …)  → 늘 열려 있는 장소라 기간이 없음(dates · last_held 모두 null, months 는 1~12)
genre("분야별로 보기"의 칸)는 services/genre.py 가 정합니다.
"""

from services.genre import genre_of

# 날짜가 정해진(한 번 열리고 끝나는) 분야 → 태그로 붙일 이름. 분야를 더하면 여기에 한 줄 더합니다.
DATED_KIND_TAGS = {"popup": "팝업", "exhibition": "전시", "performance": "공연"}


def months_between(start: str, end: str) -> list[int]:
    """기간에 걸친 달 목록: 2026-11-20 ~ 2027-01-04 → [11, 12, 1]"""
    year, month = int(start[:4]), int(start[5:7])
    end_year, end_month = int(end[:4]), int(end[5:7])
    months = []
    while (year, month) <= (end_year, end_month):
        months.append(month)
        month += 1
        if month > 12:
            month, year = 1, year + 1
    return months


ALL_MONTHS = list(range(1, 13))


def to_festival(row: dict) -> dict:
    always_open = row["kind"] == "space" or not row.get("start_date")
    if always_open:
        period, months = None, ALL_MONTHS
    else:
        start, end = str(row["start_date"])[:10], str(row["end_date"])[:10]
        period, months = {"start": start, "end": end}, months_between(start, end)
    kind_tag = DATED_KIND_TAGS.get(row["kind"])
    is_dated = kind_tag is not None
    tags = list(row.get("tags") or [])
    if kind_tag and kind_tag not in tags:
        tags = [kind_tag, *tags]
    image = None
    if row.get("image_url"):
        image = {
            "src": row["image_url"],
            "alt": row.get("image_alt") or "",
            "license": row.get("image_license") or "",
            "page": row.get("image_page"),
        }
    return {
        "id": row["id"],
        "kind": row["kind"],
        "genre": genre_of(row),
        "icon": row["icon"],
        "name": row["name"],
        "region": row["region"],
        "place": row.get("place") or "",
        "lat": row["lat"],
        "lng": row["lng"],
        "months": months,
        "dates": period if is_dated else None,
        "last_held": None if is_dated else period,
        "homepage": row.get("homepage"),
        "summary": row.get("summary") or "",
        "highlights": list(row.get("highlights") or []),
        "tags": tags,
        "source": row.get("source") or "",
        "indoor": row.get("indoor"),  # true 실내 · false 야외 · null 모름 (비 오는 날 실내 추천)
        "image": image,
    }


def list_festivals(repo) -> list[dict]:
    rows = repo.list_festivals()
    # 문화공간은 시작 날짜가 없어 DB 가 id 순(book- → lib- → space-)으로 주므로, 서점만 몰려 보이지 않게 이름 순으로 섞습니다.
    events = [row for row in rows if row["kind"] != "space"]
    spaces = sorted((row for row in rows if row["kind"] == "space"), key=lambda row: row["name"])
    return [to_festival(row) for row in events + spaces]
