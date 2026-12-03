"""특별한 제주: 다음 장날 계산(순수 함수)과 /local 주소."""

from datetime import date

import pytest

from services.local_places import is_market_day, next_market_day


@pytest.mark.parametrize(
    ("today", "days", "expected"),
    [
        (date(2026, 12, 7), [2, 7], "2026-12-07"),    # 오늘이 장날이면 오늘
        (date(2026, 12, 8), [2, 7], "2026-12-12"),
        (date(2026, 12, 28), [2, 7], "2027-01-02"),   # 해 넘김
        (date(2026, 12, 29), [5, 10], "2026-12-30"),  # 끝자리 0 은 10일장
        (date(2026, 12, 31), [1, 6], "2026-12-31"),   # 31일은 1 · 6 장
        (date(2026, 11, 30), [1, 6], "2026-12-01"),   # 31일이 없는 달
    ],
)
def test_next_market_day(today, days, expected):
    assert next_market_day(days, today) == expected


def test_no_market_days():
    assert next_market_day([], date(2026, 12, 7)) is None


def test_is_market_day_tenth():
    assert is_market_day(date(2026, 12, 20), [5, 10])
    assert not is_market_day(date(2026, 12, 20), [2, 7])


def test_list_in_section_order(client):
    body = client.get("/local").json()
    assert body["total"] == 5
    assert [p["id"] for p in body["items"]] == ["market-a", "olle-1", "olle-2", "food-a", "myth-a"]


def test_market_has_next_day_others_null(client):
    items = {p["id"]: p for p in client.get("/local").json()["items"]}
    assert items["market-a"]["market_days"] == [2, 7]
    assert items["market-a"]["next_market_day"] is not None
    assert items["market-a"]["info"] == [{"label": "장날", "value": "2 · 7일"}]
    assert items["food-a"]["next_market_day"] is None
    assert items["food-a"]["menus"] == ["성게국"]
    assert items["olle-1"]["course"] == {"number": "1"}


def test_filter_section(client):
    body = client.get("/local", params={"section": "olle"}).json()
    assert [p["id"] for p in body["items"]] == ["olle-1", "olle-2"]


def test_unknown_section_is_422(client):
    assert client.get("/local", params={"section": "space"}).status_code == 422


def test_detail_and_404(client):
    assert client.get("/local/food-a").json()["name"] == "갯것이"
    response = client.get("/local/nope")
    assert response.status_code == 404
    assert response.json() == {"detail": "그런 곳이 없어요"}
