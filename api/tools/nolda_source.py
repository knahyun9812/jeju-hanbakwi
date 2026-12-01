"""두 번째 출처: 제주특별자치도 전시문화행사정보(제주놀다, 공공데이터포털 15082029) → 전시 · 공연 행.

- 주소: https://www.jejunolda.com/api/event/ (키 필요 없음, JSON, 무료 · 이용허락범위 제한 없음)
- 제주문예회관 행사는 첫 번째 출처(culture_seed.VENUES["jac"])가 더 자세해서 여기서는 뺍니다.
- 전시회 → 전시, 콘서트 · 연주회 · 무용 · 연극 등 → 공연. 교육/체험 · 기타 · 축제(부스 모집 공고 등)는 뺍니다.
- 좌표가 비어 있으면(0.0) NO_COORDS 표의 좌표를 씁니다. 거기에도 없으면 지도에 못 올려 뺍니다.
"""

import html
import json
import re
from datetime import datetime, timedelta, timezone

URL = "https://www.jejunolda.com/api/event/?pageSize=500"
PAGE = "https://www.jejunolda.com"
KOREA = timezone(timedelta(hours=9))

KINDS = {
    "전시회": "exhibition",
    "콘서트": "performance", "연주회": "performance", "무용": "performance", "연극": "performance",
    "버스킹": "performance", "전통공연": "performance", "아동극": "performance", "뮤지컬": "performance",
}
INDOOR = {"IN": True, "OUT": False}  # 원본 locTag: IN(실내) · OUT(야외) · 그 밖(실내ㆍ외)은 모름(None)
SKIP_WORDS = ("모집", "공고", "점검", "보수관리")  # 행사가 아닌 안내 글
DUPLICATE_INSTITUTES = ("제주도문예회관",)       # 첫 번째 출처에 있음

# 원본에 좌표가 없는 곳: OpenStreetMap 에서 찾은 위치(2026-12-01). 건물이 없으면 도로 위치라 대략입니다.
NO_COORDS = {
    "키위새스테이션": (33.25471, 126.55742),
    "스튜디오126": (33.51274, 126.52082),
    "비아아트": (33.5138, 126.52722),
    "Be IN;(비인)": (33.50954, 126.53285),
    "제주성안교회": (33.48967, 126.53838),
    "헌마공신 김만일기념관": (33.34053, 126.69981),
    "제주아트플랫폼": (33.51159, 126.52261),
}


def kst_day(ms) -> str:
    """1796050800000(밀리초) → '2026-12-01' (한국 날짜)"""
    return datetime.fromtimestamp(int(ms) / 1000, KOREA).date().isoformat()


def _text(value) -> str:
    return " ".join(html.unescape(str(value or "")).split())


_TAG = re.compile(r"</?[a-zA-Z][^>]*>")  # <p> · <br/> · <span …> (영문으로 시작하는 HTML 태그만. <GLOW 빛나고있다> 같은 제목은 그대로)


def plain(value) -> str:
    """소개 글의 HTML 태그를 지우고 한 줄로"""
    return _text(_TAG.sub(" ", html.unescape(str(value or ""))))


def lat_lng(item: dict) -> tuple[float, float] | None:
    """원본은 x · y 에 위도 · 경도가 뒤바뀌어 들어오기도 해서 값의 크기로 가립니다."""
    nums = [float(item.get("x") or 0), float(item.get("y") or 0)]
    lat = next((n for n in nums if 33.0 < n < 34.0), None)
    lng = next((n for n in nums if 126.0 < n < 127.0), None)
    if lat and lng:
        return round(lat, 6), round(lng, 6)
    for name in (_text(item.get("instituteName")), _text(item.get("location"))):
        for key, coords in NO_COORDS.items():
            if name and (key in name or name in key):
                return coords
    return None


def venue_name(item: dict) -> str:
    institute, location = _text(item.get("instituteName")), _text(item.get("location"))
    if institute and institute != "None":
        return institute
    return location if location != "None" else ""


def to_rows(items: list[dict], today: str, until: str, fix_text=lambda s: s) -> list[dict]:
    rows = []
    for item in items:
        kind = KINDS.get(item.get("categoryName", ""))
        name = fix_text(_text(item.get("name")))
        if not kind or not name or any(w in name for w in SKIP_WORDS):
            continue
        if _text(item.get("instituteName")) in DUPLICATE_INSTITUTES:
            continue
        start, end = kst_day(item["start"]), kst_day(item["end"])
        if end < today or start > until:
            continue
        coords = lat_lng(item)
        address = _text(f"{item.get('addr1') or ''} {item.get('addr2') or ''}")
        if coords is None or ("제주" not in address and "서귀포" not in address):
            continue  # 지도에 올릴 수 없거나 제주가 아닌 행사(원본에 서울 전시가 섞여 있음)
        place = fix_text(venue_name(item)) or address
        price = _text(item.get("ticketPrice"))
        price = "무료" if price in ("", "0") and item.get("payTag") == "FREE" else price
        time = _text(item.get("time"))
        highlights = [x for x in (f"시간 {time}" if time and len(time) <= 40 else "", price if len(price) <= 40 else "") if x]
        intro = fix_text(plain(item.get("intro")))
        host = fix_text(_text(item.get("host") or item.get("oversee") or item.get("ownerName")))
        word = "공연" if kind == "performance" else "전시"
        summary = intro[:120] + ("…" if len(intro) > 120 else "") if intro else (f"{host} 주최 {word}" if host else f"{place} {word}")
        links = [_text(item.get(k)) for k in ("link", "sns1", "book1")]
        homepage = next((u for u in links if u.startswith("http")), PAGE)
        image = _text(item.get("thumbUrl") or item.get("imageUrl"))
        rows.append({
            "id": f"nolda-{item['seq']}",
            "kind": kind,
            "icon": "theater" if kind == "performance" else "palette",
            "name": name,
            "region": "서귀포시" if "서귀포" in address else "제주시",
            "indoor": INDOOR.get(item.get("locTag")),
            "place": place,
            "lat": coords[0],
            "lng": coords[1],
            "start_date": start,
            "end_date": end,
            "homepage": homepage,
            "summary": summary,
            "highlights": highlights,
            "image_url": image.replace("http://", "https://", 1) if image else None,
        })
    # 원본에 장소 이름이 비어 주소만 남은 행: 같은 좌표의 다른 행사 장소 이름을 빌려 씁니다.
    names = {(r["lat"], r["lng"]): r["place"] for r in rows if not r["place"].startswith("제주특별자치도")}
    for r in rows:
        if r["place"].startswith("제주특별자치도"):
            r["place"] = names.get((r["lat"], r["lng"]), r["place"])
    return rows


def parse(body: bytes) -> list[dict]:
    return json.loads(body).get("items") or []
