"""제주 지역축제 · 팝업 (내 주제): 주소 GET /festivals, 모양 바꾸기, 넣을 데이터(seed) 점검."""

import re
from pathlib import Path

from services.festivals import months_between, to_festival
from tests.fakes import make_festival_row

FESTIVAL_KEYS = {
    "id", "kind", "icon", "name", "region", "place", "lat", "lng", "months", "dates", "last_held",
    "homepage", "summary", "highlights", "tags", "source", "image",
}


def test_festivals_list_shape(client):
    body = client.get("/festivals").json()
    assert body["total"] == 3
    assert [f["id"] for f in body["items"]] == ["canola", "street-art", "winter-popup"]
    assert set(body["items"][0]) == FESTIVAL_KEYS


def test_festival_has_last_held_not_dates(client):
    canola = client.get("/festivals").json()["items"][0]
    assert canola["kind"] == "festival"
    assert canola["months"] == [4]
    assert canola["dates"] is None
    assert canola["last_held"] == {"start": "2026-04-04", "end": "2026-04-05"}
    assert canola["image"]["license"] == "CC0"


def test_popup_gets_dates_and_tag(client):
    popup = client.get("/festivals").json()["items"][2]
    assert popup["dates"] == {"start": "2026-12-20", "end": "2027-01-10"}
    assert popup["last_held"] is None
    assert popup["months"] == [12, 1]   # 해를 넘김
    assert popup["tags"] == ["팝업", "먹거리"]


def test_festival_without_image_is_null(client):
    assert client.get("/festivals").json()["items"][1]["image"] is None


def test_empty_table(client, repo):
    repo.festivals = []
    assert client.get("/festivals").json() == {"items": [], "total": 0}


def test_months_between():
    assert months_between("2026-09-04", "2026-11-13") == [9, 10, 11]
    assert months_between("2026-01-01", "2026-01-01") == [1]
    assert months_between("2026-11-20", "2027-01-04") == [11, 12, 1]


def test_popup_tag_not_doubled():
    row = make_festival_row("p", "popup", "2026-12-01", "2026-12-02", ["팝업", "먹거리"])
    assert to_festival(row)["tags"] == ["팝업", "먹거리"]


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
