"""목록을 나눠 받기 (docs/api.md 「목록을 나눠 받기」): 끝까지 넘기면 개수가 맞고, 마지막은 next_cursor null,
size 는 1~50, 검색어 · 필터는 이어지는 요청에도 그대로 걸립니다."""

import pytest

import main
from auth import get_current_user, get_optional_user
from config import settings
from routers import local as local_router
from schemas import User
from services import festival_detail
from services.festivals import days_for
from services.paging import slice_page
from tests.fakes import make_festival_row, make_local_row

TODAY = "2026-12-07"   # 월요일


@pytest.fixture(autouse=True)
def fixed_today(monkeypatch):
    """오늘에 따라 끝난 팝업이 빠지므로 날짜를 고정합니다."""
    monkeypatch.setattr(festival_detail, "korea_today", lambda: TODAY)
    monkeypatch.setattr(local_router, "korea_today", lambda: TODAY)


def walk(client, path, **params):
    """처음엔 cursor 없이, 그다음부터는 받은 next_cursor 를 그대로 넣어 끝까지 받습니다. → (모든 항목, 묶음마다 응답)"""
    items, pages, cursor = [], [], None
    while True:
        query = dict(params) if cursor is None else {**params, "cursor": cursor}
        response = client.get(path, params=query)
        assert response.status_code == 200, response.text
        body = response.json()
        pages.append(body)
        items += body["items"]
        cursor = body["next_cursor"]
        if cursor is None:
            return items, pages
        assert len(pages) < 100, "끝나지 않음"


def many_festivals(repo, count=45):
    """12월에 열리는 축제를 count 개. 이름 · 날짜를 일부러 같게 해 동점을 만듭니다(id 로 줄 세우는지 보려고)."""
    rows = []
    for n in range(count):
        row = make_festival_row(f"f{n:02d}", "festival", "2026-12-01", "2026-12-31", ["꽃"] if n % 3 == 0 else [])
        row["name"] = "겨울 축제"
        row["region"] = "제주시" if n % 2 == 0 else "서귀포시"
        rows.append(row)
    repo.festivals = rows


# ---------------------------------------------------------------- 공통 약속

def test_slice_page_rules():
    assert slice_page(list(range(45)), 0, 20)["next_cursor"] == 20
    assert slice_page(list(range(45)), 20, 20)["next_cursor"] == 40
    last = slice_page(list(range(45)), 40, 20)
    assert last["items"] == [40, 41, 42, 43, 44] and last["next_cursor"] is None
    assert slice_page(list(range(40)), 20, 20)["next_cursor"] is None   # 딱 맞아떨어져도 빈 묶음을 더 주지 않음
    assert slice_page([], 0, 20) == {"items": [], "next_cursor": None, "total": 0}


LISTS = [("/festivals", {}), ("/local", {}), ("/reviews", {"kind": "festival", "place_id": "canola"})]


@pytest.mark.parametrize(("path", "base"), LISTS)
@pytest.mark.parametrize("bad", [{"size": 0}, {"size": 51}, {"cursor": -1}])
def test_size_and_cursor_limits(client, path, base, bad):
    assert client.get(path, params={**base, **bad}).status_code == 422


@pytest.mark.parametrize(("path", "base"), LISTS)
def test_size_50_is_ok(client, path, base):
    assert client.get(path, params={**base, "size": 50}).status_code == 200


# ---------------------------------------------------------------- 문화생활

def test_festivals_walk_to_the_end(client, repo):
    many_festivals(repo)
    items, pages = walk(client, "/festivals", size=20)
    assert [len(p["items"]) for p in pages] == [20, 20, 5]
    assert [p["next_cursor"] for p in pages] == [20, 40, None]
    assert len(items) == pages[0]["total"] == 45
    ids = [f["id"] for f in items]
    assert len(set(ids)) == 45                      # 겹침 없음
    assert ids == sorted(ids)                       # 동점이면 id 순 → 늘 같은 순서


def test_festivals_filter_kept_on_every_page(client, repo):
    many_festivals(repo)
    items, pages = walk(client, "/festivals", size=7, region="제주시", tag="꽃")
    expected = {f"f{n:02d}" for n in range(45) if n % 2 == 0 and n % 3 == 0}
    assert {f["id"] for f in items} == expected
    assert pages[0]["total"] == len(expected) == 8
    assert all(f["region"] == "제주시" and "꽃" in f["tags"] for f in items)


def test_festivals_search_word(client, repo):
    many_festivals(repo, 5)
    repo.festivals[3]["highlights"] = ["감귤 따기"]
    body = client.get("/festivals", params={"q": "감귤"}).json()
    assert [f["id"] for f in body["items"]] == ["f03"] and body["next_cursor"] is None


def test_festivals_hide_ended_popup_and_keep_all_list(client):
    """오늘(12-07) 기준: 겨울 팝업(12-20 ~ 1-10)은 아직 안 끝남. 목록은 이번 달에 가까운 순."""
    ids = [f["id"] for f in client.get("/festivals").json()["items"]]
    assert ids == ["winter-popup", "canola", "street-art"]
    assert client.get("/festivals/all").json()["total"] == 3   # 지도용 전체는 그대로


def test_festivals_bad_filter_is_422(client):
    assert client.get("/festivals", params={"genre": "cafe"}).status_code == 422
    assert client.get("/festivals", params={"when": "tomorrow"}).status_code == 422
    assert client.get("/festivals", params={"month": 13}).status_code == 422


def test_days_for_weekend():
    assert days_for("weekend", "2026-12-07") == ["2026-12-12", "2026-12-13"]   # 월요일 → 다가오는 토 · 일
    assert days_for("weekend", "2026-12-13") == ["2026-12-13"]                 # 일요일 → 그날만
    assert days_for("today", TODAY) == [TODAY]
    assert days_for(None, TODAY) is None


# ---------------------------------------------------------------- 특별한 제주

def many_oreums(repo, count=33):
    efforts = ["가볍게", "보통", "땀 좀 나요"]
    repo.local_places = [
        make_local_row(f"o{n:02d}", "oreum", "같은 오름", {"oreum": {"effort": efforts[n % 3]}}) for n in range(count)
    ]


def test_local_walk_to_the_end(client, repo):
    many_oreums(repo)
    items, pages = walk(client, "/local", size=10, section="oreum")
    assert [p["next_cursor"] for p in pages] == [10, 20, 30, None]
    ids = [p["id"] for p in items]
    assert len(ids) == len(set(ids)) == pages[0]["total"] == 33
    assert ids == sorted(ids)


def test_local_filter_kept_on_every_page(client, repo):
    many_oreums(repo)
    items, pages = walk(client, "/local", size=4, section="oreum", filter="보통")
    assert pages[0]["total"] == 11
    assert len(items) == 11 and all(p["oreum"]["effort"] == "보통" for p in items)


def test_local_unknown_filter_is_422(client):
    assert client.get("/local", params={"section": "oreum", "filter": "quiet"}).status_code == 422
    assert client.get("/local", params={"filter": "보통"}).status_code == 422   # 칸 없이 거르개만


def test_local_all_is_whole_list(client):
    assert client.get("/local/all").json()["total"] == 5


# ---------------------------------------------------------------- 후기

def test_reviews_walk_and_counts_over_all(client, repo):
    for n in range(25):
        repo.add_review({"user_id": f"u{n}", "kind": "festival", "place_id": "canola", "author": "ab**",
                         "body": f"좋아요 {n}", "emotion": "joy", "tags": []})
    items, pages = walk(client, "/reviews", kind="festival", place_id="canola", size=10)
    assert [len(p["items"]) for p in pages] == [10, 10, 5]
    assert pages[-1]["next_cursor"] is None
    assert len({r["id"] for r in items}) == 25
    assert [r["id"] for r in items] == list(range(25, 0, -1))   # 최신 순
    assert all(p["total"] == 25 and p["emotions"] == {"joy": 25} for p in pages)   # 묶음이 아니라 전체로 셈


# ---------------------------------------------------------------- 관리자

def test_admin_users_search_kept_on_every_page(client, repo, monkeypatch):
    monkeypatch.setattr(settings, "admin_emails", ["boss@example.com"])
    admin = User(id="00000000-0000-0000-0000-0000000000aa", email="boss@example.com")
    repo.add_profile(admin.id, admin.email)
    for n in range(23):
        repo.add_profile(f"00000000-0000-0000-0000-{n:012d}", f"{'jeju' if n % 2 else 'seoul'}{n}@example.com")
    main.app.dependency_overrides[get_current_user] = lambda: admin
    main.app.dependency_overrides[get_optional_user] = lambda: admin
    items, pages = walk(client, "/admin/users", size=5, q="jeju")
    assert pages[0]["total"] == 11 and len(items) == 11
    assert all("jeju" in u["email"] for u in items)
    assert pages[-1]["next_cursor"] is None
    assert client.get("/admin/users", params={"size": 51}).status_code == 422


def test_reviews_mine_is_first_even_if_old(client, repo):
    """내 글이 오래돼 둘째 묶음에 있을 자리여도 첫 묶음 맨 앞에 옵니다."""
    repo.add_review({"user_id": "me", "kind": "festival", "place_id": "canola", "author": "me**",
                     "body": "내 글", "emotion": None, "tags": []})
    for n in range(12):
        repo.add_review({"user_id": f"u{n}", "kind": "festival", "place_id": "canola", "author": "ab**",
                         "body": f"글 {n}", "emotion": None, "tags": []})
    me = User(id="me", email="me@example.com")
    main.app.dependency_overrides[get_optional_user] = lambda: me
    first = client.get("/reviews", params={"kind": "festival", "place_id": "canola", "size": 5}).json()
    assert first["items"][0]["mine"] is True and first["items"][1]["id"] == 13
    items, _ = walk(client, "/reviews", kind="festival", place_id="canola", size=5)
    assert len({r["id"] for r in items}) == 13


# ---------------------------------------------------------------- 문화생활 상태 칩(status)

def status_rows(repo):
    """오늘(12-07) 기준: 진행 중 둘(끝 12-10 · 12-20) · 곧 시작 하나 · 끝난 것 둘 · 문화공간 하나"""
    late = make_festival_row("now-late", "exhibition", "2026-11-01", "2026-12-20", [])
    soon_end = make_festival_row("now-soon-end", "exhibition", "2026-12-01", "2026-12-10", [])
    coming = make_festival_row("coming", "exhibition", "2026-12-15", "2027-01-15", [])
    old = make_festival_row("ended-old", "exhibition", "2026-09-01", "2026-09-30", [])
    recent = make_festival_row("ended-recent", "exhibition", "2026-11-01", "2026-12-06", [])
    space = make_festival_row("lib", "space", "2026-01-01", "2026-01-01", [])
    space["start_date"] = space["end_date"] = None
    repo.festivals = [late, soon_end, coming, old, recent, space]


def ids(client, **params):
    return [f["id"] for f in walk(client, "/festivals", **params)[0]]


def test_status_now_is_open_today_and_ending_first(client, repo):
    status_rows(repo)
    assert ids(client, status="now") == ["now-soon-end", "now-late", "lib"]


def test_status_soon_is_not_yet_open(client, repo):
    status_rows(repo)
    assert ids(client, status="soon") == ["coming"]


def test_status_past_is_recently_ended(client, repo):
    status_rows(repo)
    assert ids(client, status="past") == ["ended-recent"]   # ended-old(9월 끝)는 30일이 넘어 빠짐


def test_no_status_keeps_old_rule(client, repo):
    status_rows(repo)
    assert set(ids(client)) == {"now-late", "now-soon-end", "coming", "lib"}


def test_bad_status_is_rejected(client):
    assert client.get("/festivals", params={"status": "later"}).status_code == 422


def test_end_of_current_moves_yearly_festival_to_this_year():
    from services.festivals import end_of_current
    yearly = {"dates": None, "last_held": {"start": "2025-12-20", "end": "2026-01-05"}}
    assert end_of_current(yearly, "2026-12-25") == "2027-01-05"   # 해를 넘기는 축제를 12월에 보면 다음 해
    assert end_of_current(yearly, "2026-01-02") == "2026-01-05"


def test_status_past_only_last_30_days(client, repo):
    """지난 칩은 끝난 지 30일 안 된 것만(11-07 끝은 딱 30일 전이라 들어가고, 11-06 끝은 빠짐)"""
    status_rows(repo)
    repo.festivals += [
        make_festival_row("ended-30", "exhibition", "2026-10-01", "2026-11-07", []),
        make_festival_row("ended-31", "exhibition", "2026-10-01", "2026-11-06", []),
    ]
    assert ids(client, status="past") == ["ended-recent", "ended-30"]


def test_counts_per_status_ignore_chosen_status(client, repo):
    status_rows(repo)
    for status in (None, "now", "past"):
        params = {"status": status} if status else {}
        body = client.get("/festivals", params=params).json()
        assert body["counts"] == {"now": 3, "soon": 1, "past": 1}   # ended-old(9월)는 30일 넘어 빠짐
