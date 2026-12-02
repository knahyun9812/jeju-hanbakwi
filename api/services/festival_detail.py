"""문화생활 상세: 공식 정보 표 · 공식 데이터로 계산한 꿀팁 · 장소 안내.

꿀팁은 DB 에 있는 사실(기간, 요금, 같은 장소의 다른 행사, 공식 누리집의 휴관일)로만 만듭니다.
방문 후기처럼 지어낸 문장은 넣지 않습니다. (AI 꿀팁은 services/ai_tips.py, 화면에 "AI 참고용"으로 따로 표시)
"""

from datetime import date, datetime, timedelta, timezone

from services.festivals import to_festival

KOREA = timezone(timedelta(hours=9))  # 배포 서버는 세계 표준시라, 한국 날짜는 +9시간으로 셉니다


def korea_today() -> str:
    return datetime.now(KOREA).date().isoformat()


# 장소 안내: 공식 누리집에서 확인한 것만 적습니다 (2026-12-01 확인). 장소를 더하면 한 줄 더합니다.
VENUE_GUIDES = {
    "제주문예회관": {
        "name": "제주문예회관",
        "address": "제주특별자치도 제주시 동광로 69 (일도이동)",
        "notes": [
            "버스: 간선 201 · 지선 425-2, 간선 201-1 · 220-1 · 230-1 · 260 등",
            "정기 휴관: 1월 1일, 설날 · 추석 당일",
            "문의: 운영과 064-710-7605",
        ],
        "page": "https://www.jeju.go.kr/jejuculture/info/map.htm",
    },
    "제주돌문화공원": {
        "name": "제주돌문화공원",
        "address": "제주특별자치도 제주시 조천읍 남조로 2023",
        "notes": [
            "관람 시간 09:00 ~ 18:00 (표는 17:00까지)",
            "휴원: 매주 월요일(공휴일이면 그다음 평일), 1월 1일, 설날 · 추석 당일",
            "주차장이 있어요",
        ],
        "page": "https://www.jeju.go.kr/jejustonepark/intro/guide.htm",
    },
}

KIND_WORD = {"festival": "축제", "popup": "팝업", "exhibition": "전시", "performance": "공연", "sport": "스포츠"}
ANNUAL = ("festival", "sport")  # 해마다 열려서 "올해 개최 기간"으로 예상하는 분야


def _short(day: str) -> str:
    """'2026-12-05' → '12.5'"""
    return f"{int(day[5:7])}.{int(day[8:10])}"


def _days(a: str, b: str) -> int:
    return (date.fromisoformat(b) - date.fromisoformat(a)).days


def venue_of(place: str) -> dict | None:
    """'제주문예회관 대극장' → 제주문예회관 안내"""
    return next((guide for name, guide in VENUE_GUIDES.items() if place.startswith(name)), None)


SPACE_LABELS = ("쉬는 날", "여는 시간")


def info_items(festival: dict) -> list[dict]:
    """공식 정보 표: 기간(문화공간은 운영) · 장소 · (시간 · 요금 · 이용 안내) · 소개 · 출처"""
    period = festival["dates"] or festival["last_held"]
    if period is None:  # 문화공간(space): 기간이 없는 장소
        items = [{"label": "운영", "value": "상시 운영"}]
    else:
        when = _short(period["start"]) if period["start"] == period["end"] else f"{_short(period['start'])} ~ {_short(period['end'])}"
        items = [{"label": "올해 개최" if festival["kind"] in ANNUAL else "기간", "value": f"{period['start'][:4]}년 {when}"}]
    items.append({"label": "장소", "value": f"{festival['region']} · {festival['place']}".strip(" ·")})
    for text in festival["highlights"]:
        if festival["kind"] in ("exhibition", "performance"):
            # 전시 · 공연의 highlights 는 "시간 19:30" · "무료" · "5,000원" 같은 관람 안내
            label, value = ("시간", text[3:]) if text.startswith("시간 ") else ("요금", text)
            items.append({"label": label, "value": value})
        elif festival["kind"] == "space":
            # 문화공간의 highlights 는 "쉬는 날 매주 월요일" · "여는 시간 평일 09:00~18:00" 같은 이용 안내.
            # 앞머리를 칸 이름으로 떼어 써서, 같은 이름의 칸이 두 번 나오지 않게 합니다.
            label = next((head for head in SPACE_LABELS if text.startswith(head + " ")), None)
            items.append({"label": label, "value": text[len(label) + 1:]} if label else {"label": "이용 안내", "value": text})
    if festival["summary"]:
        items.append({"label": "소개", "value": festival["summary"]})
    items.append({"label": "출처", "value": festival["source"] or "직접 입력"})
    return items


def data_tips(festival: dict, others: list[dict], today: str) -> list[str]:
    """공식 데이터로 계산한 꿀팁. others 는 다른 행사들(같은 장소 · 같은 기간을 찾을 때 씀)."""
    tips: list[str] = []
    kind = festival["kind"]
    if kind == "space":
        tips.append("기간이 정해진 행사가 아니라 늘 운영하는 곳이에요. 쉬는 날 · 여는 시간은 바뀔 수 있으니 가기 전에 공식 안내로 확인하세요.")
        return tips
    if kind in ANNUAL:
        held = festival["last_held"]
        when = _short(held["start"]) if held["start"] == held["end"] else f"{_short(held['start'])} ~ {_short(held['end'])}"
        tips.append(
            f"{held['start'][:4]}년엔 {when}에 열렸어요. "
            "해마다 비슷한 때 열리니 가기 전에 공식 안내로 올해 날짜를 확인하세요."
        )
        if int(today[5:7]) in festival["months"]:
            tips.append(f"이번 달에 열리는 {KIND_WORD[kind]}예요.")
    else:
        start, end = festival["dates"]["start"], festival["dates"]["end"]
        if end < today:
            tips.append("이미 끝난 행사예요.")
        elif start <= today:
            left = _days(today, end)
            tips.append("오늘이 마지막 날이에요." if left == 0 else f"지금 열려 있어요. 끝나기 {left}일 전이에요.")
        else:
            tips.append(f"{_days(today, start)}일 뒤({_short(start)})에 시작해요.")
        if start == end and kind == "performance":
            tips.append("하루만 하는 공연이에요. 날짜와 시간을 꼭 확인하세요.")
        if any("무료" in h for h in festival["highlights"]):
            tips.append("무료로 볼 수 있어요.")
        if kind == "popup":
            tips.append("이 팝업은 화면 확인용 샘플이에요. 실제 행사가 아닙니다.")
        # 같은 장소에서 기간이 겹치는 다른 전시 · 공연
        venue = venue_of(festival["place"])
        if venue and end >= today:
            same = [
                o for o in others
                if o["id"] != festival["id"] and o["kind"] in ("exhibition", "performance")
                and o["place"].startswith(venue["name"]) and o["dates"]
                and o["dates"]["start"] <= end and o["dates"]["end"] >= max(start, today)
            ]
            counts = {k: sum(o["kind"] == k for o in same) for k in ("exhibition", "performance")}
            parts = [f"{KIND_WORD[k]} {n}건" for k, n in counts.items() if n]
            if parts:
                tips.append(f"같은 기간 {venue['name']}에서 {' · '.join(parts)}도 열려요. 함께 둘러보세요.")
    return tips


def get_detail(repo, festival_id: str, today: str) -> dict | None:
    row = repo.get_festival(festival_id)
    if row is None:
        return None
    festival = to_festival(row)
    others = [to_festival(r) for r in repo.list_festivals()]
    venue = venue_of(festival["place"])
    return {**festival, "info": info_items(festival), "tips": data_tips(festival, others, today), "venue": venue}
