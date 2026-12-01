"""지역축제 · 팝업: DB 행(row) → 화면이 쓰는 모양(docs/api.md 의 Festival)으로 바꾸는 일.

DB 에는 시작일 · 종료일만 저장하고, "몇 월에 열리는지"는 여기서 계산합니다(같은 정보를 두 번 적지 않기).
축제와 팝업은 kind 한 칸으로 나뉩니다.
  festival → 기간을 last_held(공공데이터의 올해 개최 기간)로
  popup    → 기간을 dates(열리는 기간)로, tags 맨 앞에 "팝업"
"""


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


def to_festival(row: dict) -> dict:
    start, end = str(row["start_date"])[:10], str(row["end_date"])[:10]
    period = {"start": start, "end": end}
    is_popup = row["kind"] == "popup"
    tags = list(row.get("tags") or [])
    if is_popup and "팝업" not in tags:
        tags = ["팝업", *tags]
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
        "icon": row["icon"],
        "name": row["name"],
        "region": row["region"],
        "place": row.get("place") or "",
        "lat": row["lat"],
        "lng": row["lng"],
        "months": months_between(start, end),
        "dates": period if is_popup else None,
        "last_held": None if is_popup else period,
        "homepage": row.get("homepage"),
        "summary": row.get("summary") or "",
        "highlights": list(row.get("highlights") or []),
        "tags": tags,
        "source": row.get("source") or "",
        "image": image,
    }


def list_festivals(repo) -> list[dict]:
    return [to_festival(row) for row in repo.list_festivals()]
