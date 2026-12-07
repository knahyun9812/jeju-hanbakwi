"""제주 지역축제 · 팝업 (내 주제): 주소 GET /festivals, 모양 바꾸기, 넣을 데이터(seed) 점검."""

import re
from pathlib import Path

from services.festivals import months_between, to_festival
from tests.fakes import make_festival_row

FESTIVAL_KEYS = {
    "id", "kind", "genre", "icon", "name", "region", "place", "lat", "lng", "months", "dates", "last_held",
    "homepage", "summary", "highlights", "tags", "source", "indoor", "image",
}


def test_festivals_list_shape(client):
    body = client.get("/festivals/all").json()
    assert body["total"] == 3
    assert [f["id"] for f in body["items"]] == ["canola", "street-art", "winter-popup"]
    assert set(body["items"][0]) == FESTIVAL_KEYS


def test_festival_has_last_held_not_dates(client):
    canola = client.get("/festivals/all").json()["items"][0]
    assert canola["kind"] == "festival"
    assert canola["months"] == [4]
    assert canola["dates"] is None
    assert canola["last_held"] == {"start": "2026-04-04", "end": "2026-04-05"}
    assert canola["image"]["license"] == "CC0"


def test_popup_gets_dates_and_tag(client):
    popup = client.get("/festivals/all").json()["items"][2]
    assert popup["dates"] == {"start": "2026-12-20", "end": "2027-01-10"}
    assert popup["last_held"] is None
    assert popup["months"] == [12, 1]   # 해를 넘김
    assert popup["tags"] == ["팝업", "먹거리"]


def test_festival_without_image_is_null(client):
    assert client.get("/festivals/all").json()["items"][1]["image"] is None


def test_empty_table(client, repo):
    repo.festivals = []
    assert client.get("/festivals/all").json() == {"items": [], "total": 0}


def test_months_between():
    assert months_between("2026-09-04", "2026-11-13") == [9, 10, 11]
    assert months_between("2026-01-01", "2026-01-01") == [1]
    assert months_between("2026-11-20", "2027-01-04") == [11, 12, 1]


def test_popup_tag_not_doubled():
    row = make_festival_row("p", "popup", "2026-12-01", "2026-12-02", ["팝업", "먹거리"])
    assert to_festival(row)["tags"] == ["팝업", "먹거리"]


def test_exhibition_and_performance_are_dated_with_kind_tag():
    exhibition = to_festival(make_festival_row("e", "exhibition", "2026-12-05", "2026-12-10", []))
    assert exhibition["dates"] == {"start": "2026-12-05", "end": "2026-12-10"}
    assert exhibition["last_held"] is None
    assert exhibition["tags"] == ["전시"]
    performance = to_festival(make_festival_row("p", "performance", "2026-12-08", "2026-12-08", []))
    assert performance["dates"] == {"start": "2026-12-08", "end": "2026-12-08"}
    assert performance["months"] == [12]
    assert performance["tags"] == ["공연"]


# ---------------------------------------------------------------- 전시 · 공연 공공데이터 → seed

from tools.culture_seed import clean_title, fix_text, parse_items, poster_url, to_rows  # noqa: E402

SAMPLE_XML = """<?xml version="1.0" encoding="UTF-8"?><jejunetApi><items>
<item><seq>1</seq><title>&lt;대관&gt; 「제주피아노앙상블 정기연주회」 19:30</title><categoryName>공연</categoryName>
  <cover>http://www.jeju.go.kr/files/exhibition/a.jpg</cover><coverThumb>http://www.jeju.go.kr/files/exhibition/a_t.jpg</coverThumb>
  <start>2026-12-09</start><end>2026-12-09</end><hour>19:30</hour><pay>무료</pay><locNames>대극장</locNames><owner>앙상블</owner></item>
<item><seq>2</seq><title>청년작가전</title><categoryName>전시</categoryName>
  <start>2026-12-21</start><end>2026-12-30</end><locNames>제1전시실</locNames></item>
<item><seq>3</seq><title>청년작가전</title><categoryName>전시</categoryName>
  <start>2026-12-21</start><end>2026-12-30</end><locNames>제2전시실</locNames></item>
<item><seq>4</seq><title>지난 공연</title><categoryName>공연</categoryName><start>2026-11-01</start><end>2026-11-01</end></item>
<item><seq>6</seq><title>&lt;대관&gt; 「겨울 음악회」 미정</title><categoryName>공연</categoryName>
  <start>2027-01-09</start><end>2027-01-09</end><hour>미정</hour><owner>-</owner><tel>-</tel></item>
<item><seq>5</seq><title>예정</title><categoryName>공연</categoryName><start>2026-12-20</start><end>2026-12-20</end></item>
</items></jejunetApi>""".encode()


def test_clean_title():
    assert clean_title("<대관> 「제주피아노앙상블 제15회 정기연주회」 19:30") == "제주피아노앙상블 제15회 정기연주회"
    assert clean_title("<자체> 「고트 GOTT」 17:00") == "고트 GOTT"
    # 앞머리가 없는 전시 제목은 「」 밖도 이름이라 그대로
    assert clean_title("작품 전시회 「치유를 나누다」") == "작품 전시회 「치유를 나누다」"


def test_culture_rows_skip_past_and_placeholders_and_merge_halls():
    rows = to_rows(parse_items(SAMPLE_XML), "jac", today="2026-12-01", until="2027-03-01")
    assert [r["id"] for r in rows] == ["jac-1", "jac-2", "jac-6"]   # 지난 공연 · '예정' 칸은 뺌
    concert, show, winter = rows
    # 원본의 "-" · "미정" 은 빈 칸으로: "- 주최 공연 · 문의 -" 가 되지 않게
    assert winter["summary"] == "제주문예회관 공연" and winter["highlights"] == []
    assert concert["kind"] == "performance" and concert["icon"] == "theater"
    assert concert["name"] == "제주피아노앙상블 정기연주회"
    assert concert["highlights"] == ["시간 19:30", "무료"]
    assert show["kind"] == "exhibition"
    assert show["place"] == "제주문예회관 제1전시실 · 제2전시실"   # 전시실 둘을 하나로
    assert concert["image_url"] == "https://www.jeju.go.kr/files/exhibition/a_t.jpg"   # 작은 판 · https
    assert show["image_url"] is None   # 포스터 없는 전시


def test_poster_url_prefers_small_https():
    assert poster_url({"cover": "http://x/a.jpg", "coverThumb": "http://x/a_t.jpg"}) == "https://x/a_t.jpg"
    assert poster_url({"cover": "http://x/a.jpg"}) == "https://x/a.jpg"
    assert poster_url({}) is None


# ---------------------------------------------------------------- 넣을 데이터 점검

SEED = Path(__file__).parents[2] / "supabase" / "seed_festivals.sql"


def test_seed_has_16_festivals_with_free_photos():
    sql = SEED.read_text(encoding="utf-8")
    rows = [line for line in sql.splitlines() if line.startswith("  ('")]
    assert len(rows) == 16
    ids = [re.match(r"  \('([^']+)'", line).group(1) for line in rows]
    assert len(set(ids)) == 16
    for line in rows:
        # 사진은 저작권 걱정 없는 CC0 · 퍼블릭 도메인만
        assert "'CC0'" in line or "'퍼블릭 도메인'" in line, line[:40]
        lat, lng = map(float, re.search(r"'(?:제주시|서귀포시)', '[^']*', ([\d.]+), ([\d.]+)", line).groups())
        assert 33.1 < lat < 33.6 and 126.1 < lng < 127.0, line[:40]


POPUP_SEED = Path(__file__).parents[2] / "supabase" / "seed_popups.sql"


def test_popup_seed_has_20_marked_samples():
    sql = POPUP_SEED.read_text(encoding="utf-8")
    rows = [line for line in sql.splitlines() if line.startswith("  ('")]
    assert len(rows) == 20
    for line in rows:
        assert "'popup', '샘플', 'store'" in line, line[:40]   # 팝업 · 샘플 표시 · 가게 그림
        assert "(샘플)'" in line, line[:40]                    # 이름에도 샘플 표시
        assert "'CC0'" in line or "'퍼블릭 도메인'" in line, line[:40]
        start, end = re.findall(r"'(\d{4}-\d{2}-\d{2})'", line)
        assert start <= end, line[:40]
        lat, lng = map(float, re.search(r"'(?:제주시|서귀포시)', '[^']*', ([\d.]+), ([\d.]+)", line).groups())
        assert 33.1 < lat < 33.6 and 126.1 < lng < 127.0, line[:40]


CULTURE_SEED = Path(__file__).parents[2] / "supabase" / "seed_culture.sql"


def test_culture_seed_is_public_data_exhibitions_and_performances():
    sql = CULTURE_SEED.read_text(encoding="utf-8")
    rows = [line for line in sql.splitlines() if line.startswith("  ('")]
    assert len(rows) >= 20
    kinds = {re.match(r"  \('[^']+', '(\w+)'", line).group(1) for line in rows}
    assert kinds == {"exhibition", "performance"}
    for line in rows:
        assert "'공공데이터'" in line, line[:40]
        assert "<대관>" not in line and "'예정'" not in line, line[:40]
        # 포스터는 https 작은 판만(원본은 수 MB), 없으면 null
        assert not re.search(r"'http://[^']+\.(jpg|jpeg|png|gif)'", line), line[:40]   # 그림만 https 필수(링크는 http 도 됨)
        assert "'공공데이터'" in line or line.rstrip(",").endswith("null, null, null, null)"), line[:40]
        start, end = re.findall(r"'(\d{4}-\d{2}-\d{2})'", line)
        assert start <= end, line[:40]
        lat, lng = map(float, re.search(r"'(?:제주시|서귀포시)', '[^']*', ([\d.]+), ([\d.]+)", line).groups())
        assert 33.1 < lat < 33.6 and 126.1 < lng < 127.0, line[:40]


def test_fix_text_corrects_source_typos():
    assert fix_text("천사랑 어린이짖ㅂ") == "천사랑 어린이집"
    assert fix_text("(사)한국전통예약총연합회 제주도지부") == "(사)한국전통예악총연합회 제주도지부"
    assert fix_text("여성묵화작가회 □ 묵향, 탐라를 품다") == "여성묵화작가회 · 묵향, 탐라를 품다"


def test_no_broken_hangul_on_screen_data():
    """화면에 나가는 seed 글에 낱자모(ㄱ ㅂ ㅏ …)가 섞이면 거의 오타입니다."""
    root = Path(__file__).parents[2] / "supabase"
    for name in ("seed_festivals.sql", "seed_popups.sql", "seed_culture.sql", "seed_ai_tips.sql"):
        for line in (root / name).read_text(encoding="utf-8").splitlines():
            if line.startswith("  ("):
                assert not re.search(r"[ㄱ-ㆎ]", line), f"{name}: {line[:60]}"
                assert " □ " not in line, f"{name}: {line[:60]}"


# ---------------------------------------------------------------- 두 번째 출처: 제주놀다(전시문화행사정보)

from tools import nolda_source  # noqa: E402


def nolda_item(seq, category="전시회", name="개인전", start="2026-12-01", end="2026-12-06", **extra):
    day_ms = lambda d: int(__import__("datetime").datetime.fromisoformat(d + "T00:00:00+09:00").timestamp() * 1000)
    item = {"seq": seq, "categoryName": category, "name": name, "start": day_ms(start), "end": day_ms(end),
            "addr1": "제주특별자치도 제주시 중앙로3길 36", "instituteName": "산지천갤러리", "x": "126.528", "y": "33.515",
            "payTag": "FREE", "ticketPrice": "", "time": "10:00-18:00"}
    item.update(extra)
    return item


def test_nolda_rows_kinds_skip_and_coords():
    items = [
        nolda_item("1"),                                                     # 전시 (x · y 가 뒤바뀐 좌표)
        nolda_item("2", "콘서트", "송년음악회", "2026-12-17", "2026-12-17", x="33.24633", y="126.550"),
        nolda_item("3", "기타", "참가업체 모집 공고"),                          # 행사가 아님
        nolda_item("4", "교육/체험", "체험 교실"),                              # 전시 · 공연이 아님
        nolda_item("5", instituteName="제주도문예회관"),                        # 첫 번째 출처와 겹침
        nolda_item("6", addr1="서울 성북구 동소문로", instituteName="TINC"),      # 제주가 아님
        nolda_item("7", instituteName="None", location="None", x="0", y="0"), # 좌표 없음 · 표에도 없음
        nolda_item("8", "전시회", "지난 전시", "2026-10-01", "2026-11-01"),      # 끝남
        nolda_item("9", instituteName=None, location=None),                  # 장소 이름 없음 → 같은 좌표에서 빌림
    ]
    rows = nolda_source.to_rows(items, today="2026-12-01", until="2027-03-01")
    assert [r["id"] for r in rows] == ["nolda-1", "nolda-2", "nolda-9"]
    show, concert, nameless = rows
    assert show["kind"] == "exhibition" and show["lat"] == 33.515 and show["lng"] == 126.528
    assert show["indoor"] is None   # 시험용 원본에 locTag 가 없으면 모름
    assert show["highlights"] == ["시간 10:00-18:00", "무료"] and show["region"] == "제주시"
    assert concert["kind"] == "performance" and concert["icon"] == "theater"
    assert nameless["place"] == "산지천갤러리"


def test_nolda_missing_coords_use_table():
    item = nolda_item("1", instituteName="제주아트플랫폼", x="0.0", y="0.0")
    assert nolda_source.lat_lng(item) == nolda_source.NO_COORDS["제주아트플랫폼"]
    assert nolda_source.kst_day(1796050800000) == "2026-12-01"


def test_nolda_intro_html_is_removed_but_title_brackets_stay():
    assert nolda_source.plain("<p>2026 산지천갤러리&nbsp;상설전</p><br/>") == "2026 산지천갤러리 상설전"
    item = nolda_item("1", name="김다슬 개인전 <GLOW 빛나고있다>", intro="<p>빛을 그린 <b>그림</b></p>")
    row = nolda_source.to_rows([item], today="2026-12-01", until="2027-03-01")[0]
    assert row["name"] == "김다슬 개인전 <GLOW 빛나고있다>" and row["summary"] == "빛을 그린 그림"


def test_space_has_no_period_and_is_open_every_month():
    # 문화공간(서점 · 도서관 …)은 기간이 없는 장소: 날짜 칸이 비고, 1~12월 모두 열린 곳으로
    row = {**make_festival_row("book", "space", None, None, []), "start_date": None, "end_date": None}
    space = to_festival(row)
    assert space["dates"] is None and space["last_held"] is None
    assert space["months"] == list(range(1, 13))
    assert space["genre"] == "space"
    assert space["tags"] == []   # 날짜가 정해진 분야가 아니라 태그를 붙이지 않음


def test_spaces_come_after_events_in_name_order():
    # 문화공간은 DB 가 id 순(book- → lib-)으로 주지만, 화면에 서점만 몰리지 않게 이름 순으로 섞어 행사 뒤에 둡니다
    from services.festivals import list_festivals

    def space(fid, name):
        return {**make_festival_row(fid, "space", None, None, []), "name": name}

    class Repo:
        def list_festivals(self):
            return [space("book-1", "하늘서점"), space("lib-1", "가람도서관"),
                    make_festival_row("show", "exhibition", "2026-12-01", "2026-12-20", [])]

    assert [f["id"] for f in list_festivals(Repo())] == ["show", "lib-1", "book-1"]
