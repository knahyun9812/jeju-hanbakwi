"""제주 문화생활(축제 · 팝업 · 전시 · 공연): DB 행(row) → 화면이 쓰는 모양(docs/api.md 의 Festival)으로 바꾸는 일.

DB 에는 시작일 · 종료일만 저장하고, "몇 월에 열리는지"는 여기서 계산합니다(같은 정보를 두 번 적지 않기).
네 분야는 kind 한 칸으로 나뉩니다.
  festival · sport               → 기간을 last_held(공공데이터의 올해 개최 기간)로. 해마다 다시 열림
  popup · exhibition · performance → 기간을 dates(열리는 기간)로, tags 맨 앞에 분야 이름("팝업" · "전시" · "공연")
  space(문화공간: 서점 · 도서관 …)  → 늘 열려 있는 장소라 기간이 없음(dates · last_held 모두 null, months 는 1~12)
genre("분야별로 보기"의 칸)는 services/genre.py 가 정합니다.
"""

from datetime import date, timedelta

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


# ---------------------------------------------------------------- 거르기 · 줄 세우기 (GET /festivals)
# 예전에는 화면(web lib/festivals.ts 의 filterFestivals)이 하던 일입니다. 나눠 받으려면 서버가 같은 규칙으로 거르고
# 늘 같은 순서로 줄 세워야 해서(마지막에 id) 여기로 옮겼습니다. 날짜는 모두 "2026-12-05" 글자(한국 날짜)로 비교합니다.

SPORT_WINDOW_MONTHS = 2   # 스포츠는 이번 달부터 이 달 수 안에 열리는 것만(먼 일정은 숨김)
PAST_DAYS = 30            # 「지난」 칩은 끝난 지 이 날 수 안 된 것만(오래된 것까지 보여 주면 목록이 끝없이 길어짐)


def months_until(festival: dict, month: int) -> int:
    """이번 달부터 몇 달 뒤에 열리는지(0 = 이번 달). 12월 → 1월은 1달 뒤."""
    return min((m - month) % 12 for m in festival["months"])


def is_ended(festival: dict, today: str) -> bool:
    """이미 끝난 팝업 · 전시 · 공연인지(축제는 해마다 열리므로 끝나지 않음)"""
    return festival["dates"] is not None and festival["dates"]["end"] < today


def is_shown_now(festival: dict, today: str) -> bool:
    if festival["kind"] != "sport":
        return True
    return months_until(festival, int(today[5:7])) <= SPORT_WINDOW_MONTHS


def days_for(when: str | None, today: str) -> list[str] | None:
    """언제(today · weekend · 2026-12-05) → 확인할 날짜들. 이번 주말: 토요일이면 [토, 일], 일요일이면 [일]."""
    if when is None:
        return None
    if when == "today":
        return [today]
    if when == "weekend":
        day = date.fromisoformat(today)
        weekday = (day.weekday() + 1) % 7   # 0 = 일요일 … 6 = 토요일 (화면과 같은 셈)
        if weekday == 0:
            return [today]
        saturday = day + timedelta(days=6 - weekday)
        return [saturday.isoformat(), (saturday + timedelta(days=1)).isoformat()]
    return [when]


def is_on_day(festival: dict, day: str) -> bool:
    """그날 열리는지. 축제는 지난 개최 기간을 같은 해로 옮겨 "월-일"로 비교합니다(해를 넘기는 축제 포함)."""
    if festival["kind"] == "space":
        return True
    if festival["dates"]:
        return festival["dates"]["start"] <= day <= festival["dates"]["end"]
    held = festival["last_held"]
    if not held:
        return False
    md, start, end = day[5:], held["start"][5:], held["end"][5:]
    return start <= md <= end if start <= end else (md >= start or md <= end)


def end_of_current(festival: dict, today: str) -> str:
    """진행 중인 것이 끝나는 날(「끝나는 날이 가까운 순」 정렬용). 축제는 올해 개최 기간의 끝을 오늘이 든 해로 옮깁니다."""
    if festival["dates"]:
        return festival["dates"]["end"]
    held = festival["last_held"]
    if not held:
        return "9999-12-31"   # 문화공간: 끝이 없음
    year = int(today[:4])
    start_md, end_md = held["start"][5:], held["end"][5:]
    # 해를 넘기는 축제(12월 ~ 1월)를 12월에 보면 끝은 다음 해
    if start_md > end_md and today[5:] >= start_md:
        year += 1
    return f"{year}-{end_md}"


def matches_status(festival: dict, status: str | None, today: str) -> bool:
    """상태 칩: now 진행 중 · soon 곧 시작 · past 지난 · None(진행 중 + 곧 시작)"""
    if status == "past":
        since = (date.fromisoformat(today) - timedelta(days=PAST_DAYS)).isoformat()
        return is_ended(festival, today) and festival["dates"]["end"] >= since
    if is_ended(festival, today) or not is_shown_now(festival, today):
        return False
    if status == "now":
        return is_on_day(festival, today)
    if status == "soon":
        return festival["kind"] != "space" and not is_on_day(festival, today)
    return True


def matches(festival: dict, filters: dict, today: str) -> bool:
    if not matches_status(festival, filters.get("status"), today):
        return False
    if filters.get("genre") and festival["genre"] != filters["genre"]:
        return False
    if filters.get("tag") and filters["tag"] not in festival["tags"]:
        return False
    if filters.get("region") and festival["region"] != filters["region"]:
        return False
    if filters.get("month") and filters["month"] not in festival["months"]:
        return False
    days = days_for(filters.get("when"), today)
    if days and not any(is_on_day(festival, day) for day in days):
        return False
    if filters.get("indoor") and festival["indoor"] is not True:
        return False
    keyword = (filters.get("q") or "").strip()
    if keyword and keyword not in " ".join([festival["name"], festival["place"], *festival["highlights"]]):
        return False
    return True


def sort_key(festival: dict, month: int) -> tuple:
    """문화공간(늘 열림)은 맨 뒤 → 이번 달에 가까운 순 → 시작 날짜 → 이름 → id (동점이 없게)"""
    start = festival["dates"]["start"] if festival["dates"] else ""
    return (festival["kind"] == "space", months_until(festival, month), start, festival["name"], festival["id"])


STATUSES = ("now", "soon", "past")


def count_by_status(festivals: list[dict], filters: dict, today: str) -> dict:
    """같은 조건(status 만 빼고)에서 칩마다 몇 곳인지: {"now": 12, "soon": 15, "past": 5}"""
    return {s: sum(matches(f, {**filters, "status": s}, today) for f in festivals) for s in STATUSES}


def search_festivals(repo, filters: dict, today: str, festivals: list[dict] | None = None) -> list[dict]:
    """조건에 맞는 것을 늘 같은 순서로 전부. 나눠 주기는 services/paging.py.
    festivals 를 주면 DB 를 다시 읽지 않습니다(같은 요청에서 개수도 셀 때)."""
    month = int(today[5:7])
    found = [f for f in (festivals if festivals is not None else list_festivals(repo)) if matches(f, filters, today)]
    status = filters.get("status")
    if status == "now":
        return sorted(found, key=lambda f: (f["kind"] == "space", end_of_current(f, today), f["name"], f["id"]))
    if status == "past":
        # 이름 · id 순으로 먼저 세운 뒤 끝난 날 늦은 순으로(안정 정렬이라 같은 날이면 이름 순이 남음)
        by_name = sorted(found, key=lambda f: (f["name"], f["id"]))
        return sorted(by_name, key=lambda f: f["dates"]["end"], reverse=True)
    return sorted(found, key=lambda f: sort_key(f, month))
