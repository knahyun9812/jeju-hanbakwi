"""제주 전시 · 공연 공공데이터 → supabase/seed_culture.sql 만들기.

실행 (api 폴더에서):  python -m tools.culture_seed
결과 파일을 Supabase SQL Editor(또는 로컬 도커 DB)에서 실행하면 festivals 테이블에 전시 · 공연이 들어갑니다.

출처: 제주특별자치도 OpenAPI (공공데이터포털 15057632 · 15057370, 무료 · 이용허락범위 제한 없음, 키 필요 없음)
  - 제주문화예술진흥원(제주문예회관) 공연/전시 정보
  - 제주돌문화공원 전시 정보

왜 서버가 실시간으로 부르지 않고 seed 로 넣나: 축제 · 팝업과 같은 테이블 · 같은 주소(GET /festivals)로 보여 주기 위해서입니다.
일정이 바뀌면 이 명령을 다시 실행해 seed 를 새로 만들고 다시 넣습니다(같은 id 는 덮어씀).
포스터: API 가 함께 주는 커버 이미지(공공데이터 설명에 "홍보물과 안내 화면 제작에도 활용할 수 있다")의
  작은 판(_t, 수십 KB)을 https 주소로 씁니다. 원본은 1~15MB 라 화면이 느려집니다. 포스터가 없는 행사는 픽토그램.
"""

import re
import sys
import urllib.request
import xml.etree.ElementTree as ET
from datetime import date, timedelta
from pathlib import Path

from tools import nolda_source

API = "http://www.jeju.go.kr/rest/JejuExhibitionService"

# 장소 좌표는 OpenStreetMap 에서 찾은 건물 위치입니다.
VENUES = {
    "jac": {
        "url": f"{API}/getJejucultureExhibitionList?pageSize=20000",
        "name": "제주문예회관",
        "lat": 33.50446,
        "lng": 126.53500,
        "homepage": "https://www.jeju.go.kr/jejuculture/index.htm",
    },
    "stone": {
        "url": f"{API}/getStoneparkExhibitionList?pageSize=5000",
        "name": "제주돌문화공원",
        "lat": 33.44960,
        "lng": 126.65879,
        "homepage": "https://www.jeju.go.kr/jejustonepark/index.htm",
    },
}

# 원본의 "<대관> 「공연 이름」 19:00" 에서 「」 안만 꺼냅니다.
_BRACKET = re.compile(r"「(.+?)」")


def clean_title(title: str) -> str:
    """'<대관> 「제주피아노앙상블 제15회 정기연주회」 19:30' → '제주피아노앙상블 제15회 정기연주회'

    「」 만 꺼내는 것은 '<대관>' 처럼 앞머리가 붙은 공연 제목일 때뿐입니다.
    '작품 전시회 「치유를 나누다」' 같은 전시 제목은 「」 밖도 이름이라 그대로 둡니다.
    """
    found = _BRACKET.search(title) if title.startswith("<") else None
    name = found.group(1) if found else re.sub(r"^<[^>]*>\s*", "", title)
    return " ".join(name.split())


# 원본 데이터의 오탈자 고침표. 규칙을 복잡하게 만들지 않고, 찾을 때마다 한 줄 더합니다. (틀린 글 → 바른 글)
CORRECTIONS = {
    "어린이짖ㅂ": "어린이집",                      # 낱자모가 섞인 오타
    "한국전통예약총연합회": "한국전통예악총연합회",  # 예악(禮樂)
    " □ ": " · ",                                # 깨진 구분 기호
    "Tea Houses)'": "Tea Houses)",               # 짝 없는 따옴표
    "ㆍ": "·",                                   # 가운뎃점 자리에 쓴 옛 한글 모음(아래아)
}


def fix_text(text: str) -> str:
    for wrong, right in CORRECTIONS.items():
        text = text.replace(wrong, right)
    return text


def parse_items(xml_bytes: bytes) -> list[dict]:
    """XML 응답 → 항목 목록(글자만, 오탈자 고침표 적용). 빈 칸은 '' 로."""
    items = ET.fromstring(xml_bytes).find("items")
    if items is None:
        return []
    return [{child.tag: fix_text((child.text or "").strip()) for child in item} for item in items]


def _blank(value: str) -> str:
    """'-' · '미정' 처럼 값이 없다는 표시는 빈 칸으로"""
    return "" if value.strip() in ("-", "미정") else value.strip()


def poster_url(item: dict) -> str | None:
    """작은 포스터(coverThumb, 없으면 cover)를 https 로. 화면(https)에서 http 그림은 막히기 때문입니다."""
    url = item.get("coverThumb") or item.get("cover")
    return url.replace("http://", "https://", 1) if url else None


def kind_of(item: dict) -> str:
    """공연 → performance, 그 밖(전시 · 돌문화공원 기획전) → exhibition"""
    return "performance" if item.get("categoryName") == "공연" else "exhibition"


def to_rows(items: list[dict], venue_key: str, today: str, until: str) -> list[dict]:
    """오늘 이후 끝나고 until 전에 시작하는 행사만 DB 행으로. 같은 행사가 전시실마다 따로 있으면 하나로 합칩니다."""
    venue = VENUES[venue_key]
    rows: dict[tuple, dict] = {}
    for item in items:
        start, end, title = item.get("start", ""), item.get("end", ""), item.get("title", "")
        if not start or not end or end < today or start > until:
            continue
        name = clean_title(title)
        if not name or name == "예정":  # 대관 자리만 잡아 둔 칸
            continue
        hall = item.get("locNames", "")
        key = (name, start, end)
        if key in rows:  # 제1 · 제2 · 제3전시실에 같은 전시 → 장소만 이어 붙임
            row = rows[key]
            if hall and hall not in row["place"]:
                row["place"] += f" · {hall}"
            continue
        kind = kind_of(item)
        # 원본은 모르는 칸을 "-" 로 적기도 해서 빈 칸으로 봅니다.
        hour, pay, owner, tel = (_blank(item.get(k, "")) for k in ("hour", "pay", "owner", "tel"))
        highlights = [x for x in (f"시간 {hour}" if hour else "", pay) if x]
        # 장소는 place 칸에 따로 보여 주므로 소개에는 주최 · 문의만 적습니다.
        kind_word = "공연" if kind == "performance" else "전시"
        summary_parts = [f"{owner} 주최 {kind_word}" if owner else f"{venue['name']} {kind_word}", f"문의 {tel}" if tel else ""]
        rows[key] = {
            "id": f"{venue_key}-{item['seq']}",
            "kind": kind,
            "icon": "theater" if kind == "performance" else "palette",
            "name": name,
            "place": f"{venue['name']} {hall}".strip(),
            "lat": venue["lat"],
            "lng": venue["lng"],
            "start_date": start,
            "end_date": end,
            "homepage": venue["homepage"],
            "summary": " · ".join(p for p in summary_parts if p),
            "highlights": highlights,
            "region": "제주시",
            "indoor": True,  # 문예회관 극장 · 전시실, 돌문화공원 전시관
            "image_url": poster_url(item),
        }
    return sorted(rows.values(), key=lambda r: (r["start_date"], r["id"]))


def _sql_text(value: str | None) -> str:
    return "null" if value is None else "'" + value.replace("'", "''") + "'"


def _sql_array(values: list[str]) -> str:
    return "array[" + ", ".join(_sql_text(v) for v in values) + "]::text[]" if values else "'{}'::text[]"


def to_sql(rows: list[dict], made_on: str) -> str:
    head = (
        f"-- seed_culture.sql — 제주 전시 · 공연 (공공데이터, {made_on} 에 api/tools/culture_seed.py 로 만듦)\n"
        "-- 004_culture_kinds.sql · 006_festival_indoor.sql 다음에 실행합니다. 같은 id 는 덮어쓰므로 여러 번 실행해도 안전합니다.\n"
        "-- 출처: 제주특별자치도 OpenAPI — 제주문화예술진흥원 공연/전시 정보, 제주돌문화공원 전시 정보,\n"
        "--       제주특별자치도 전시문화행사정보(제주놀다, 문예회관 밖 도내 공연장 · 미술관) (모두 이용허락범위 제한 없음)\n"
        "-- 포스터: 같은 API 의 커버 이미지 작은 판(https). 없는 행사는 image_url 이 null(화면은 픽토그램)\n"
        "-- 지난 행사 한꺼번에 지우기: delete from public.festivals where kind in ('exhibition', 'performance') and end_date < current_date;\n\n"
    )
    values = ",\n".join(
        "  ("
        + ", ".join([
            _sql_text(r["id"]), _sql_text(r["kind"]), "'공공데이터'", _sql_text(r["icon"]), _sql_text(r["name"]),
            _sql_text(r["region"]), _sql_text(r["place"]), str(r["lat"]), str(r["lng"]),
            _sql_text(r["start_date"]), _sql_text(r["end_date"]), _sql_text(r["homepage"]),
            _sql_text(r["summary"]), _sql_array(r["highlights"]), "'{}'::text[]",
            {True: "true", False: "false"}.get(r.get("indoor"), "null"),
            *(
                [_sql_text(r["image_url"]), _sql_text(f"{r['name']} 포스터"), "'공공데이터'", _sql_text(r["homepage"])]
                if r["image_url"]
                else ["null", "null", "null", "null"]
            ),
        ])
        + ")"
        for r in rows
    )
    return (
        head
        + "insert into public.festivals\n"
        + "  (id, kind, source, icon, name, region, place, lat, lng, start_date, end_date, homepage, summary, highlights, tags,\n"
        + "   indoor, image_url, image_alt, image_license, image_page)\n"
        + "values\n"
        + values
        + "\non conflict (id) do update set\n"
        + "  kind = excluded.kind, icon = excluded.icon, name = excluded.name, place = excluded.place,\n"
        + "  start_date = excluded.start_date, end_date = excluded.end_date, homepage = excluded.homepage,\n"
        + "  summary = excluded.summary, highlights = excluded.highlights, indoor = excluded.indoor, image_url = excluded.image_url,\n"
        + "  image_alt = excluded.image_alt, image_license = excluded.image_license, image_page = excluded.image_page,\n"
        + "  updated_at = now();\n"
    )


def main(today: date | None = None, months: int = 3) -> None:
    today = today or date.today()
    until = (today + timedelta(days=31 * months)).isoformat()
    rows = []
    for key, venue in VENUES.items():
        with urllib.request.urlopen(venue["url"], timeout=60) as response:
            rows += to_rows(parse_items(response.read()), key, today.isoformat(), until)
    # 두 번째 출처: 문예회관 밖 도내 공연장 · 미술관 (tools/nolda_source.py)
    with urllib.request.urlopen(nolda_source.URL, timeout=60) as response:
        rows += nolda_source.to_rows(nolda_source.parse(response.read()), today.isoformat(), until, fix_text=fix_text)
    rows.sort(key=lambda r: (r["start_date"], r["id"]))
    out = Path(__file__).parents[2] / "supabase" / "seed_culture.sql"
    out.write_text(to_sql(rows, today.isoformat()), encoding="utf-8")
    counts = {k: sum(r["kind"] == k for r in rows) for k in ("exhibition", "performance")}
    print(f"{out.name}: 전시 {counts['exhibition']} · 공연 {counts['performance']} ({months}달 안, {until} 까지)")


if __name__ == "__main__":
    main(date.fromisoformat(sys.argv[1]) if len(sys.argv) > 1 else None)
