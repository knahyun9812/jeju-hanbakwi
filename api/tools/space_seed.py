"""제주 문화공간(도서관 · 서점 · 복합문화공간) 공공데이터 → supabase/seed_spaces.sql 만들기.

실행 (api 폴더에서):  python -m tools.space_seed
결과 파일을 Supabase SQL Editor(또는 로컬 도커 DB)에서 008_space_kind.sql 다음에 실행합니다.

출처 (모두 공공데이터포털, 키 필요 없음 · 이용허락범위 제한 없음)
  - 전국도서관표준데이터(15013109): 표준데이터 화면의 「시도명 = 제주」 조회 결과(HTML 표)를 읽습니다.
    공공도서관 · 장애인도서관만 씁니다. 작은도서관(약 70곳)은 아파트 · 마을 안에 있어 여행자가 들르기 어렵고
    여는 날이 들쭉날쭉해 뺍니다.
  - 한국문화정보원_전국 아동서점 상세운영정보(15089405): CSV 파일(CP949)에서 제주 행만 씁니다.
  - 복합문화공간: 제주놀다(15082029)에 행사를 연 곳 중 이름이 「문화공간」인 곳을 아래 SPACES 표에 적어 둡니다.
왜 TourAPI 가 아닌가: TourAPI 는 활용신청 · 키가 필요합니다. 이 도구는 키 없이 다시 돌릴 수 있게 했습니다.
장소는 행사가 아니라서 start_date · end_date 를 비워 둡니다(화면은 「상시 운영」).
"""

import csv
import hashlib
import io
import json
import re
import sys
import urllib.parse
import urllib.request
from datetime import date
from html.parser import HTMLParser
from pathlib import Path

PORTAL = "https://www.data.go.kr"
LIBRARY_PK = "15013109"
BOOKSTORE_PK = "15089405"
BOOKSTORE_FILE = "uddi:6dc9f26f-7625-47a1-9a96-949d1291ed5e"
HEADERS = {"User-Agent": "Mozilla/5.0 (jeju-hanbakwi seed tool)"}

LIBRARY_TYPES = ("공공도서관", "장애인도서관")

# 원본에서 서점이 아닌 곳(학습지 지점 등). 찾을 때마다 한 줄 더합니다.
SKIP_NAMES = {"웅진씽크빅"}

# 복합문화공간: 제주놀다 행사 장소 정보(주소 · 좌표)를 옮겨 적은 표 (2026-12-02)
SPACES = [
    {
        "name": "문화공간 양",
        "region": "제주시",
        "address": "제주특별자치도 제주시 거로남6길 13",
        "lat": 33.509268,
        "lng": 126.561775,
        "summary": "화북 거로마을의 작은 복합문화공간 · 전시와 작가와의 대화가 열려요",
        "homepage": "https://www.jejunolda.com",
    },
    {
        "name": "복합문화공간 라바르",
        "region": "서귀포시",
        "address": "제주특별자치도 서귀포시 중앙로 13",
        "lat": 33.245836,
        "lng": 126.561793,
        "summary": "서귀포 원도심의 복합문화공간 · 전시와 로컬 예술 행사가 열려요",
        "homepage": "https://www.jejunolda.com",
    },
]

# 원본 휴관일의 긴 법령 문구 → 짧은 말
_CLOSE_WORDS = [
    (re.compile(r"「관공서의 공휴일에 관한 규정」\s*제3조제1항제2호에 따른 대체공휴일"), "대체공휴일"),
    (re.compile(r"설연휴"), "설 연휴"),
    (re.compile(r"추석연휴"), "추석 연휴"),
    (re.compile(r"매주(?=\S)"), "매주 "),  # 매주월요일 → 매주 월요일
]


def short_id(prefix: str, *parts: str) -> str:
    """이름 · 주소가 같으면 늘 같은 id → 다시 넣어도 덮어씁니다."""
    return f"{prefix}-{hashlib.md5('|'.join(parts).encode('utf-8')).hexdigest()[:8]}"


def region_of(address: str) -> str | None:
    if "서귀포시" in address:
        return "서귀포시"
    if "제주시" in address:
        return "제주시"
    return None


def place_of(address: str) -> str:
    """'제주특별자치도 제주시 애월읍 일주서로 6339' → '애월읍 일주서로 6339' (시는 region 칸에 따로 있음)"""
    return re.sub(r"^제주특별자치도\s+(제주시|서귀포시)\s*", "", " ".join(address.split()))


def close_days(text: str) -> str:
    """'금요일+1월1일+설연휴' → '금요일 · 1월1일 · 설 연휴'"""
    for pattern, short in _CLOSE_WORDS:
        text = pattern.sub(short, text)
    return " · ".join(p.strip() for p in text.split("+") if p.strip())


def hours(open_: str, close: str) -> str | None:
    return f"{open_}~{close}" if open_ and close and open_ != "00:00" else None


class _TableReader(HTMLParser):
    """HTML 안의 <tr> 마다 칸 글자를 모읍니다(표 하나만 있는 것은 아니라 줄 단위로)."""

    def __init__(self):
        super().__init__()
        self.rows: list[list[str]] = []
        self._row: list[str] | None = None
        self._cell: list[str] | None = None

    def handle_starttag(self, tag, attrs):
        if tag == "tr":
            self._row = []
        elif tag in ("td", "th") and self._row is not None:
            self._cell = []

    def handle_endtag(self, tag):
        if tag in ("td", "th") and self._row is not None and self._cell is not None:
            self._row.append(" ".join("".join(self._cell).split()))
            self._cell = None
        elif tag == "tr" and self._row is not None:
            self.rows.append(self._row)
            self._row = None

    def handle_data(self, data):
        if self._cell is not None:
            self._cell.append(data)


def parse_library_html(html: str) -> list[dict]:
    """표준데이터 조회 화면 → 머리줄(도서관명 · 휴관일 …)로 이름 붙인 행"""
    reader = _TableReader()
    reader.feed(html)
    head = next((r for r in reader.rows if "도서관명" in r and "휴관일" in r), None)
    if head is None:
        return []
    return [dict(zip(head, r)) for r in reader.rows if len(r) == len(head) and r != head]


def library_rows(items: list[dict]) -> list[dict]:
    rows = {}
    # 원본에는 같은 도서관이 데이터기준일자만 다르게 두 번 있기도 해서, 가장 새 줄을 먼저 보고 나머지는 건너뜁니다.
    for it in sorted(items, key=lambda i: i.get("데이터기준일자", ""), reverse=True):
        if it.get("시도명") != "제주특별자치도" or it.get("도서관유형") not in LIBRARY_TYPES:
            continue
        address = it.get("소재지도로명주소", "")
        region = region_of(address) or it.get("시군구명")
        try:
            lat, lng = float(it["위도"]), float(it["경도"])
        except (KeyError, ValueError):
            continue  # 좌표가 없는 곳은 주소로 찾을 수 없어 뺍니다
        if region not in ("제주시", "서귀포시"):
            continue
        highlights = []
        if it.get("휴관일"):
            highlights.append(f"쉬는 날 {close_days(it['휴관일'])}")
        week = hours(it.get("평일운영시작시각", ""), it.get("평일운영종료시각", ""))
        sat = hours(it.get("토요일운영시작시각", ""), it.get("토요일운영종료시각", ""))
        if week:
            highlights.append(f"여는 시간 평일 {week}" + (f" · 토 {sat}" if sat else ""))
        books = it.get("자료수(도서)", "").replace(",", "")
        seats = it.get("열람좌석수", "").replace(",", "")
        facts = [it["도서관유형"]]
        if books.isdigit() and int(books) > 0:
            facts.append(f"책 {int(books):,}권")
        if seats.isdigit() and int(seats) > 0:
            facts.append(f"열람석 {int(seats):,}석")
        key = short_id("lib", it["도서관명"], address)
        if key in rows:
            continue
        rows[key] = {
            "id": key,
            "icon": "library",
            "name": it["도서관명"],
            "region": region,
            "place": place_of(address),
            "lat": lat,
            "lng": lng,
            "homepage": it.get("홈페이지주소") or None,
            "summary": " · ".join(facts),
            "highlights": highlights,
        }
    return list(rows.values())


def parse_bookstore_csv(raw: bytes) -> list[dict]:
    return list(csv.DictReader(io.StringIO(raw.decode("cp949"))))


def bookstore_rows(items: list[dict]) -> list[dict]:
    rows = []
    for it in items:
        address = it.get("도로명주소") or it.get("지번주소") or ""
        region = region_of(address)
        name = it.get("시설명", "").strip()
        if not address.startswith("제주특별자치도") or region is None or name in SKIP_NAMES:
            continue
        a, b = float(it["시설위도"]), float(it["시설경도"])
        lat, lng = (a, b) if a < b else (b, a)  # 원본은 위도 · 경도 칸이 뒤바뀐 행이 있어 크기로 바로잡습니다
        rows.append({
            "id": short_id("book", name, address),
            "icon": "book",
            "name": name,
            "region": region,
            "place": place_of(address),
            "lat": lat,
            "lng": lng,
            "homepage": None,
            "summary": "어린이 책을 파는 동네 서점",
            "highlights": ["여는 시간 · 쉬는 날은 가게마다 달라요"],
        })
    return rows


def space_rows() -> list[dict]:
    return [
        {
            "id": short_id("space", s["name"], s["address"]),
            "icon": "book",
            "name": s["name"],
            "region": s["region"],
            "place": place_of(s["address"]),
            "lat": s["lat"],
            "lng": s["lng"],
            "homepage": s["homepage"],
            "summary": s["summary"],
            "highlights": ["여는 시간 · 쉬는 날은 전시마다 달라요"],
        }
        for s in SPACES
    ]


def _sql_text(value: str | None) -> str:
    return "null" if value is None else "'" + value.replace("'", "''") + "'"


def _sql_array(values: list[str]) -> str:
    return "array[" + ", ".join(_sql_text(v) for v in values) + "]::text[]" if values else "'{}'::text[]"


def to_sql(rows: list[dict], made_on: str) -> str:
    head = (
        f"-- seed_spaces.sql — 제주 문화공간 · 도서관 · 서점 (공공데이터, {made_on} 에 api/tools/space_seed.py 로 만듦)\n"
        "-- 008_space_kind.sql 다음에 실행합니다. 같은 id 는 덮어쓰므로 여러 번 실행해도 안전합니다.\n"
        "-- 출처: 공공데이터포털 전국도서관표준데이터 · 한국문화정보원 전국 아동서점 상세운영정보 · 제주놀다 행사 장소\n"
        "--       (모두 키 필요 없음 · 이용허락범위 제한 없음)\n\n"
    )
    values = ",\n".join(
        "  ("
        + ", ".join([
            _sql_text(r["id"]), "'space'", "'공공데이터'", _sql_text(r["icon"]), _sql_text(r["name"]),
            _sql_text(r["region"]), _sql_text(r["place"]), str(r["lat"]), str(r["lng"]), "null", "null",
            _sql_text(r["homepage"]), _sql_text(r["summary"]), _sql_array(r["highlights"]), "'{}'::text[]", "true",
        ])
        + ")"
        for r in rows
    )
    return (
        head
        + "insert into public.festivals\n"
        + "  (id, kind, source, icon, name, region, place, lat, lng, start_date, end_date, homepage, summary, highlights, tags, indoor)\n"
        + "values\n"
        + values
        + "\non conflict (id) do update set\n"
        + "  kind = excluded.kind, icon = excluded.icon, name = excluded.name, region = excluded.region, place = excluded.place,\n"
        + "  lat = excluded.lat, lng = excluded.lng, start_date = null, end_date = null, homepage = excluded.homepage,\n"
        + "  summary = excluded.summary, highlights = excluded.highlights, indoor = excluded.indoor, updated_at = now();\n"
    )


def _open(url: str, data: bytes | None = None) -> bytes:
    with urllib.request.urlopen(urllib.request.Request(url, data=data, headers=HEADERS), timeout=60) as response:
        return response.read()


def fetch_libraries() -> list[dict]:
    form = urllib.parse.urlencode({
        "pageIndex": "1", "publicDataPk": LIBRARY_PK, "colCondition": "CTPRVN_NM", "searchKeyword1": "제주",
    }).encode()
    items = parse_library_html(_open(f"{PORTAL}/tcs/dss/selectStdDataDetailView.do", form).decode("utf-8"))
    if len(items) >= 500:  # 한 쪽에 500줄까지 보여 줍니다. 넘으면 다음 쪽도 읽도록 고쳐야 합니다.
        raise RuntimeError("도서관이 500곳을 넘어 다음 쪽을 읽어야 합니다")
    return items


def fetch_bookstores() -> list[dict]:
    query = urllib.parse.urlencode({"publicDataPk": BOOKSTORE_PK, "fileDetailSn": "1", "publicDataDetailPk": BOOKSTORE_FILE})
    info = json.loads(_open(f"{PORTAL}/tcs/dss/selectFileDataDownload.do?{query}"))
    file_query = urllib.parse.urlencode({"atchFileId": info["atchFileId"], "fileDetailSn": info["fileDetailSn"]})
    return parse_bookstore_csv(_open(f"{PORTAL}/cmm/cmm/fileDownload.do?{file_query}"))


def main(today: date | None = None) -> None:
    today = today or date.today()
    libraries = library_rows(fetch_libraries())
    bookstores = bookstore_rows(fetch_bookstores())
    spaces = space_rows()
    rows = sorted(libraries + bookstores + spaces, key=lambda r: (r["region"], r["name"]))
    out = Path(__file__).parents[2] / "supabase" / "seed_spaces.sql"
    out.write_text(to_sql(rows, today.isoformat()), encoding="utf-8")
    print(f"{out.name}: 도서관 {len(libraries)} · 서점 {len(bookstores)} · 복합문화공간 {len(spaces)}")


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    main()
