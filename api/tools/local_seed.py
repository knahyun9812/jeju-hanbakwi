"""「특별한 제주」 공공데이터 → supabase/seed_local.sql 만들기.

실행 (api 폴더에서):  python -m tools.local_seed
결과 파일을 Supabase SQL Editor(또는 로컬 도커 DB)에서 009_local_places.sql 다음에 실행합니다.

출처 (모두 공공데이터포털, 키 필요 없음 · 이용허락범위 제한 없음)
  - 민속오일장: 전국전통시장표준데이터(15012894)의 제주 4일장 · 5일장 — 장날(시장개설주기) · 좌표
  - 오름: 제주특별자치도_제주오름 요약설명(15096996) 90곳 + 서귀포시_이용가능 오름 현황(3082952)의 주차장 · 화장실
  - 해수욕장: 제주특별자치도_해수욕장현황(15056354) 12곳 — 좌표가 없어 local_tables.BEACH_POINTS
  - 올레길: 제주특별자치도_올레코스현황(15043496) — 좌표가 없어 local_tables.OLLE_START(출발점)
  - 향토음식: 제주특별자치도_향토음식업소 지정 현황(15110846) — 대표 메뉴 · 좌표
  - 신화와 박물관: 전국박물관미술관정보표준데이터(15017323) 중 local_tables.MYTH_MUSEUMS + MYTH_EXTRA
왜 TourAPI 가 아닌가: 키가 비어 있습니다. 이 도구는 space_seed.py 처럼 키 없이 다시 돌릴 수 있게 했습니다.
"""

import csv
import hashlib
import html
import io
import json
import re
import sys
import urllib.parse
import urllib.request
from datetime import date
from pathlib import Path

from tools import local_tables as T

PORTAL = "https://www.data.go.kr"
HEADERS = {"User-Agent": "Mozilla/5.0 (jeju-hanbakwi seed tool)"}
MARKET_PK, MUSEUM_PK = "15012894", "15017323"
OREUM_PK, OREUM_SGP_PK, BEACH_PK, OLLE_PK, FOOD_PK = "15096996", "3082952", "15056354", "15043496", "15110846"

SECTION_ICON = {"market": "store", "oreum": "mountain", "beach": "waves", "olle": "footprints", "food": "soup", "myth": "landmark"}
BEACH_SEASON = "보통 7~8월 · 올해 일정은 공고 확인"


# ---------------------------------------------------------------- 작은 계산 (테스트하는 순수 함수)

def short_id(section: str, name: str) -> str:
    """한글 이름을 주소에 쓰기 좋게: 같은 이름이면 늘 같은 id"""
    return f"{section}-{hashlib.md5(name.encode()).hexdigest()[:8]}"


def region_of(address: str) -> str:
    return "서귀포시" if "서귀포" in address else "제주시"


def parse_market_days(cycle: str) -> list[int]:
    """'2일+7일' → [2, 7], '5일+10일' → [5, 10], '매일' → []"""
    return sorted({int(n) for n in re.findall(r"(\d+)일", cycle or "")})


def days_label(days: list[int]) -> str:
    return " · ".join(str(d) for d in days) + "일"


def effort_of(relative_m: float) -> str:
    """오름 비고(땅에서 꼭대기까지 높이)로 걷기 부담 나누기"""
    if relative_m <= 50:
        return "가볍게"
    return "보통" if relative_m <= 150 else "땀 좀 나요"


def crowd_of(visitors: int) -> str:
    """해수욕장 지난해 이용객 수로 붐빔 정도"""
    if visitors < 50_000:
        return "한적해요"
    return "붐벼요" if visitors >= 150_000 else "보통"


def norm_name(name: str) -> str:
    """'송악산(절울이)' · '가시오름 ' → '송악산' · '가시오름' (두 자료의 이름 맞추기)"""
    return re.sub(r"\(.*?\)|\s", "", name or "")


def split_menus(text: str) -> list[str]:
    """'성게국, 보말국' · '오분작돌솥밥,소라.성게솥밥' → 메뉴 목록 ('.' 은 가운뎃점으로)"""
    return [m.strip().replace(".", "·") for m in (text or "").split(",") if m.strip()]


def course_number(code: str) -> str:
    """'1코스' → '1', '18-1코스' → '18-1'"""
    return code.replace("코스", "").strip()


def course_sort_key(number: str) -> int:
    """'1' → 100, '1-1' → 101, '18-2' → 1802 (코스 번호 순서)"""
    main, _, sub = number.partition("-")
    return int(main) * 100 + (int(sub) if sub else 0)


def number_or_zero(text: str) -> float:
    try:
        return float(str(text).replace(",", "").strip())
    except ValueError:
        return 0.0


def fee_label(text: str) -> str:
    fee = int(number_or_zero(text))
    return "무료" if fee == 0 else f"{fee:,}원"


def row(section, id_, name, address, lat, lng, summary, tags, info, extra, homepage=None, sort_key=0, region=None):
    return {
        "id": id_, "section": section, "sort_key": sort_key, "icon": SECTION_ICON[section], "name": name,
        "region": region or region_of(address), "address": address, "lat": round(float(lat), 6), "lng": round(float(lng), 6),
        "summary": summary, "tags": tags, "homepage": homepage or None, "extra": {**extra, "info": info},
    }


# ---------------------------------------------------------------- 칸마다 행 만들기

def market_rows(items: list[dict]) -> list[dict]:
    rows = []
    for it in items:
        name = it["시장명"]
        days = T.MARKET_DAY_CORRECTIONS.get(name) or (parse_market_days(it["시장개설주기"]) if "일장" in it["시장유형"] else [])
        if not days:
            continue  # 날마다 여는 상설시장은 뺍니다
        tags = [t for t, key in (("주차장", "주차장보유여부"), ("화장실", "공중화장실보유여부")) if it.get(key) == "Y"]
        info = [{"label": "장날", "value": days_label(days)}]
        if number_or_zero(it.get("점포수")):
            info.append({"label": "점포 수", "value": f"{int(number_or_zero(it['점포수']))}곳"})
        rows.append(row("market", short_id("market", name), name, it["소재지도로명주소"], it["위도"], it["경도"],
                        f"끝자리 {days_label(days)}에 서는 오일장", tags, info, {"market_days": days}, it.get("홈페이지주소")))
    return rows


def oreum_rows(items: list[dict], seogwipo: list[dict]) -> list[dict]:
    facilities = {norm_name(s["오름명"]): s for s in seogwipo}
    rows = []
    for it in items:
        name = it["오름명"].strip()
        if name in T.OREUM_CLOSED:
            continue
        relative, altitude = number_or_zero(it["비고(m)"]), number_or_zero(it["표고(m)"])
        effort = effort_of(relative)
        sgp = facilities.get(norm_name(name))
        parking = None if sgp is None else sgp["주차장"] == "Y"
        toilet = None if sgp is None else sgp["화장실"] == "Y"
        tags = [effort] + [t for t, ok in (("주차장", parking), ("화장실", toilet)) if ok]
        info = [{"label": "높이", "value": f"{relative:g}m (해발 {altitude:g}m)"}, {"label": "위치", "value": it["위치"]}]
        oreum = {"relative_m": relative, "altitude_m": altitude, "effort": effort, "parking": parking, "toilet": toilet}
        rows.append(row("oreum", f"oreum-{it['오름영문명'].strip()}", name, f"제주특별자치도 {it['위치']}", it["위도"], it["경도"],
                        it["설명"].strip(), tags, info, {"oreum": oreum}))
    return rows


def beach_rows(items: list[dict]) -> list[dict]:
    rows = []
    for it in items:
        name = it["해변명"].strip()
        if name not in T.BEACH_POINTS:
            raise RuntimeError(f"해수욕장 좌표가 없습니다: {name} → local_tables.BEACH_POINTS 에 더하세요")
        lat, lng = T.BEACH_POINTS[name]
        visit_cols = sorted(k for k in it if "이용객" in k)
        visitors = int(number_or_zero(it[visit_cols[-1]])) if visit_cols else 0
        crowd, shower, parking = crowd_of(visitors), number_or_zero(it["샤워장"]) > 0, int(number_or_zero(it["주차장(대)"]))
        sand = int(number_or_zero(it["백사장길이(미터)"]))
        info = [{"label": "개장", "value": BEACH_SEASON}, {"label": "백사장", "value": f"{sand}m"},
                {"label": "주차", "value": f"{parking}대"}, {"label": "지난해 이용객", "value": f"{visitors:,}명"}]
        beach = {"sand_m": sand, "shower": shower, "parking": parking, "visitors_last_year": visitors, "crowd": crowd}
        rows.append(row("beach", short_id("beach", name), f"{name} 해수욕장", f"제주특별자치도 {it['행정시']}", lat, lng,
                        f"백사장 {sand}m · {BEACH_SEASON}", [crowd] + (["샤워장"] if shower else []), info, {"beach": beach},
                        region=it["행정시"]))
    return rows


def olle_rows(items: list[dict]) -> list[dict]:
    rows = []
    for it in items:
        number = course_number(it["코스별"])
        if number not in T.OLLE_START:
            raise RuntimeError(f"올레 출발점 좌표가 없습니다: {number} → local_tables.OLLE_START 에 더하세요")
        title = it["코스명"].replace("?", "-").strip()
        branch = re.search(r"\(([AB])\)", title)
        start, _, end = it["시종점정보"].partition("-")
        distance = number_or_zero(it["거리"].replace("km", ""))
        island = number in T.OLLE_ISLANDS
        lat, lng = T.OLLE_START[number]
        tags = (["섬 코스"] if island else []) + (["짧은 길"] if distance <= 10 else [])
        info = [{"label": "거리", "value": f"{distance:g}km"}, {"label": "걸리는 시간", "value": it["소요시간정보"]},
                {"label": "출발 → 도착", "value": f"{start} → {end}"}]
        course = {"number": number, "distance_km": distance, "hours": it["소요시간정보"], "start": start, "end": end, "island": island}
        id_ = f"olle-{number}" + (branch.group(1).lower() if branch else "")
        rows.append(row("olle", id_, f"올레 {number}코스 {title}", "", lat, lng, f"{start} → {end}", tags, info,
                        {"course": course}, "https://www.jejuolle.org", course_sort_key(number),
                        region="제주시" if number in T.OLLE_JEJU_CITY else "서귀포시"))
    return rows


def food_rows(items: list[dict]) -> list[dict]:
    rows = []
    for it in items:
        name, menus = it["일반정보"].strip(), split_menus(it["비고 외"])
        info = [{"label": "대표 메뉴", "value": ", ".join(menus)}]
        rows.append(row("food", short_id("food", name), name, it["소재지 도로명주소"], it["위도"], it["경도"],
                        "제주도 지정 향토음식점", menus[:3], info, {"menus": menus}))
    return rows


def myth_rows(items: list[dict]) -> list[dict]:
    rows, seen = [], set()
    for it in items:
        name = it["시설명"].strip()
        if name not in T.MYTH_MUSEUMS or name in seen:
            continue  # 같은 곳이 두 줄인 경우(국립제주박물관)는 하나만
        seen.add(name)
        story, tags = T.MYTH_MUSEUMS[name]
        info = [{"label": "쉬는 날", "value": (it["휴관정보"] or "-").replace("+", " · ")},
                {"label": "여는 시간", "value": f"{it['평일관람시작시각']}~{it['평일관람종료시각']}"},
                {"label": "관람료(어른)", "value": fee_label(it["어른관람료"])}]
        free = ["무료"] if fee_label(it["어른관람료"]) == "무료" else []
        rows.append(row("myth", short_id("myth", name), name, it["소재지도로명주소"], it["위도"], it["경도"], story,
                        tags + free, info, {}, it.get("운영홈페이지")))
    for id_, name, address, lat, lng, story, tags in T.MYTH_EXTRA:
        rows.append(row("myth", id_, name, address, lat, lng, story, tags, [], {}, None))
    missing = set(T.MYTH_MUSEUMS) - seen
    if missing:
        raise RuntimeError(f"박물관 데이터에서 못 찾은 곳: {sorted(missing)} → 이름이 바뀌었는지 확인하세요")
    return rows


# ---------------------------------------------------------------- 받아 오기

def _open(url: str, data: bytes | None = None) -> bytes:
    with urllib.request.urlopen(urllib.request.Request(url, data=data, headers=HEADERS), timeout=60) as response:
        return response.read()


def parse_std_html(text: str, first_col: str) -> list[dict]:
    """표준데이터 화면의 표(HTML) → 행 목록. first_col 이 있는 줄을 머리줄로 씁니다."""
    lines = [[html.unescape(re.sub(r"<[^>]+>|\s+", " ", c)).strip() for c in re.findall(r"<t[hd][^>]*>(.*?)</t[hd]>", tr, re.S)]
             for tr in re.findall(r"<tr[^>]*>(.*?)</tr>", text, re.S)]
    at = next(i for i, cells in enumerate(lines) if first_col in cells)
    head = lines[at]
    return [dict(zip(head, cells)) for cells in lines[at + 1:] if len(cells) == len(head)]


def fetch_std(pk: str, first_col: str) -> list[dict]:
    form = urllib.parse.urlencode({"pageIndex": "1", "publicDataPk": pk, "colCondition": "RDNMADR", "searchKeyword1": "제주"}).encode()
    items = parse_std_html(_open(f"{PORTAL}/tcs/dss/selectStdDataDetailView.do", form).decode("utf-8"), first_col)
    if len(items) >= 500:
        raise RuntimeError("500줄을 넘어 다음 쪽을 읽어야 합니다")
    return [it for it in items if it.get("소재지도로명주소", "").startswith("제주특별자치도")]


def decode_csv(raw: bytes) -> list[dict]:
    for encoding in ("utf-8-sig", "cp949"):
        try:
            return list(csv.DictReader(io.StringIO(raw.decode(encoding))))
        except UnicodeDecodeError:
            continue
    raise RuntimeError("CSV 글자 모양을 알 수 없습니다")


def fetch_file(pk: str) -> list[dict]:
    """파일데이터: 안내 쪽에서 파일 번호(uddi)를 찾아 CSV 를 받습니다. (파일을 새로 올리면 uddi 가 바뀌어서 쪽에서 찾음)"""
    page = _open(f"{PORTAL}/data/{pk}/fileData.do").decode("utf-8")
    uddi = re.search(r"uddi:[0-9a-f-]{36}", page).group(0)
    query = urllib.parse.urlencode({"publicDataPk": pk, "fileDetailSn": "1", "publicDataDetailPk": uddi})
    info = json.loads(_open(f"{PORTAL}/tcs/dss/selectFileDataDownload.do?{query}"))
    file_query = urllib.parse.urlencode({"atchFileId": info["atchFileId"], "fileDetailSn": info["fileDetailSn"]})
    return decode_csv(_open(f"{PORTAL}/cmm/cmm/fileDownload.do?{file_query}"))


# ---------------------------------------------------------------- SQL 로 쓰기

def _sql_text(value) -> str:
    return "null" if value is None else "'" + str(value).replace("'", "''") + "'"


def _sql_array(values: list[str]) -> str:
    return "array[" + ", ".join(_sql_text(v) for v in values) + "]::text[]"


def to_sql(rows: list[dict], made_on: str) -> str:
    values = ",\n".join(
        f"  ({_sql_text(r['id'])}, {_sql_text(r['section'])}, {r['sort_key']}, {_sql_text(r['icon'])}, {_sql_text(r['name'])}, "
        f"{_sql_text(r['region'])}, {_sql_text(r['address'])}, {r['lat']}, {r['lng']}, {_sql_text(r['summary'])}, "
        f"{_sql_array(r['tags'])}, {_sql_text(r['homepage'])}, {_sql_text(json.dumps(r['extra'], ensure_ascii=False))}::jsonb)"
        for r in rows
    )
    return (
        f"-- seed_local.sql — 「특별한 제주」 {len(rows)}곳. api/tools/local_seed.py 가 {made_on} 에 만들었습니다. 손으로 고치지 마세요.\n"
        "-- 009_local_places.sql 다음에 실행합니다. (여러 번 실행해도 안전)\n"
        "insert into public.local_places (id, section, sort_key, icon, name, region, address, lat, lng, summary, tags, homepage, extra) values\n"
        + values
        + "\non conflict (id) do update set\n"
        "  section = excluded.section, sort_key = excluded.sort_key, icon = excluded.icon, name = excluded.name,\n"
        "  region = excluded.region, address = excluded.address, lat = excluded.lat, lng = excluded.lng, summary = excluded.summary,\n"
        "  tags = excluded.tags, homepage = excluded.homepage, extra = excluded.extra, updated_at = now();\n"
    )


def main(today: date | None = None) -> None:
    today = today or date.today()
    sections = {
        "오일장": market_rows(fetch_std(MARKET_PK, "시장명")),
        "오름": oreum_rows(fetch_file(OREUM_PK), fetch_file(OREUM_SGP_PK)),
        "해수욕장": beach_rows(fetch_file(BEACH_PK)),
        "올레길": olle_rows(fetch_file(OLLE_PK)),
        "향토음식": food_rows(fetch_file(FOOD_PK)),
        "신화와 박물관": myth_rows(fetch_std(MUSEUM_PK, "시설명")),
    }
    rows = [r for section_rows in sections.values() for r in section_rows]
    ids = [r["id"] for r in rows]
    if len(ids) != len(set(ids)):
        raise RuntimeError("id 가 겹칩니다")
    out = Path(__file__).parents[2] / "supabase" / "seed_local.sql"
    out.write_text(to_sql(rows, today.isoformat()), encoding="utf-8")
    print(f"{out.name}: " + " · ".join(f"{k} {len(v)}" for k, v in sections.items()))


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main()
