"""관리자 주소 (docs/api.md 「관리자 주소」). 가짜 DB 와 dependency_overrides 로 로그인을 흉내 냅니다."""

import pytest

import main
from auth import get_current_user, get_optional_user
from config import settings
from schemas import User
from services.admin import page

ADMIN = User(id="00000000-0000-0000-0000-0000000000aa", email="Boss@Example.com")
MEMBER = User(id="00000000-0000-0000-0000-0000000000bb", email="member@example.com")

NEW_FESTIVAL = {
    "kind": "festival", "icon": "flower", "name": "  새 축제  ", "region": "제주시",
    "lat": 33.5, "lng": 126.5, "start_date": "2026-05-01", "end_date": "2026-05-03",
}
NEW_LOCAL = {"section": "oreum", "icon": "mountain", "name": "새 오름", "region": "서귀포시", "lat": 33.3, "lng": 126.6}


def login_as(user):
    main.app.dependency_overrides[get_current_user] = lambda: user
    main.app.dependency_overrides[get_optional_user] = lambda: user


@pytest.fixture
def admin(client, repo, monkeypatch):
    """관리자로 로그인. ADMIN_EMAILS 는 소문자로 비교합니다."""
    monkeypatch.setattr(settings, "admin_emails", ["boss@example.com"])
    repo.add_profile(ADMIN.id, ADMIN.email)
    repo.add_profile(MEMBER.id, MEMBER.email)
    login_as(ADMIN)
    return client


# ---------------------------------------------------------------- 문지기

ADMIN_ADDRESSES = [
    ("get", "/admin/whoami", None),
    ("get", "/admin/users", None),
    ("patch", f"/admin/users/{MEMBER.id}", {"suspended": True}),
    ("get", "/admin/festivals", None),
    ("post", "/admin/festivals", NEW_FESTIVAL),
    ("patch", "/admin/festivals/canola", {"hidden": True}),
    ("get", "/admin/local", None),
    ("post", "/admin/local", NEW_LOCAL),
    ("patch", "/admin/local/olle-1", {"hidden": True}),
    ("get", "/admin/reviews", None),
    ("patch", "/admin/reviews/1", {"hidden": True}),
]


@pytest.mark.parametrize(("method", "url", "body"), ADMIN_ADDRESSES)
def test_member_gets_403_everywhere(client, repo, monkeypatch, method, url, body):
    """메뉴를 숨기는 것만으로는 부족합니다. 관리자가 아니면 서버가 모든 관리자 주소를 막아야 합니다."""
    monkeypatch.setattr(settings, "admin_emails", ["boss@example.com"])
    login_as(MEMBER)
    response = client.request(method, url, json=body)
    assert response.status_code == 403
    assert response.json()["detail"] == "관리자만 쓸 수 있어요."
    assert repo.festivals[0]["hidden"] is False   # 아무것도 바뀌지 않음


@pytest.mark.parametrize(("method", "url", "body"), ADMIN_ADDRESSES)
def test_no_login_gets_401(client, method, url, body):
    main.app.dependency_overrides.pop(get_current_user, None)
    assert client.request(method, url, json=body).status_code == 401


def test_empty_admin_emails_means_no_admin(client, monkeypatch):
    monkeypatch.setattr(settings, "admin_emails", [])
    login_as(ADMIN)
    assert client.get("/admin/whoami").status_code == 403


def test_whoami(admin):
    assert admin.get("/admin/whoami").json() == {"email": "Boss@Example.com"}


# ---------------------------------------------------------------- 나눠 받기


def test_page_next_cursor():
    assert page([1, 2], 5, 0, 2)["next_cursor"] == 2
    assert page([5], 5, 4, 2)["next_cursor"] is None
    assert page([], 0, 0, 20) == {"items": [], "next_cursor": None, "total": 0}


# ---------------------------------------------------------------- 사용자


def test_list_users_newest_first_with_search(admin, repo):
    data = admin.get("/admin/users").json()
    assert [u["email"] for u in data["items"]] == [MEMBER.email, ADMIN.email]
    assert data["total"] == 2 and data["next_cursor"] is None
    found = admin.get("/admin/users", params={"q": "MEMBER"}).json()
    assert [u["id"] for u in found["items"]] == [MEMBER.id]


def test_users_paging(admin, repo):
    for n in range(3):
        repo.add_profile(f"00000000-0000-0000-0000-00000000000{n}", f"u{n}@example.com")
    first = admin.get("/admin/users", params={"size": 2}).json()
    assert len(first["items"]) == 2 and first["next_cursor"] == 2 and first["total"] == 5
    second = admin.get("/admin/users", params={"size": 2, "cursor": first["next_cursor"]}).json()
    assert second["next_cursor"] == 4
    assert {u["id"] for u in first["items"]}.isdisjoint({u["id"] for u in second["items"]})


def test_suspend_and_release(admin, repo):
    response = admin.patch(f"/admin/users/{MEMBER.id}", json={"suspended": True})
    assert response.status_code == 200 and response.json()["suspended"] is True
    assert repo.is_suspended(MEMBER.id)
    assert admin.patch(f"/admin/users/{MEMBER.id}", json={"suspended": False}).json()["suspended"] is False


def test_admin_cannot_suspend_self(admin, repo):
    response = admin.patch(f"/admin/users/{ADMIN.id}", json={"suspended": True})
    assert response.status_code == 400
    assert response.json()["detail"] == "자기 자신은 정지할 수 없어요."
    assert not repo.is_suspended(ADMIN.id)


def test_suspend_unknown_user_404(admin):
    assert admin.patch("/admin/users/00000000-0000-0000-0000-000000000999", json={"suspended": True}).status_code == 404
    assert admin.patch("/admin/users/not-a-uuid", json={"suspended": True}).status_code == 422


def test_suspended_user_cannot_write_report_or_ask(client, repo):
    repo.add_profile(MEMBER.id, MEMBER.email, suspended=True)
    login_as(MEMBER)
    review = {"kind": "festival", "place_id": "canola", "body": "좋았어요", "emotion": None, "tags": []}
    for response in (
        client.post("/reviews", json=review),
        client.patch("/reviews/1", json={"body": "고침", "emotion": None, "tags": []}),
        client.post("/reviews/1/report"),
        client.post("/help/ask", json={"question": "찜은 어디서 보나요?"}),
    ):
        assert response.status_code == 403
        assert response.json()["detail"] == "이용이 정지된 계정이에요. 운영자에게 문의해 주세요."
    # 보기는 됩니다
    assert client.get("/reviews", params={"kind": "festival", "place_id": "canola"}).status_code == 200


# ---------------------------------------------------------------- 여행지: 숨김


def test_hidden_festival_disappears_from_public_but_not_admin(admin):
    assert admin.patch("/admin/festivals/canola", json={"hidden": True}).json()["hidden"] is True
    assert "canola" not in [f["id"] for f in admin.get("/festivals/all").json()["items"]]
    assert admin.get("/festivals/canola").status_code == 404
    admin_ids = [f["id"] for f in admin.get("/admin/festivals").json()["items"]]
    assert "canola" in admin_ids
    only_hidden = admin.get("/admin/festivals", params={"hidden": "true"}).json()
    assert [f["id"] for f in only_hidden["items"]] == ["canola"]
    # 숨긴 곳에는 새 후기를 쓸 수 없습니다
    review = {"kind": "festival", "place_id": "canola", "body": "좋았어요", "emotion": None, "tags": []}
    assert admin.post("/reviews", json=review).status_code == 404


def test_unhide_festival(admin):
    admin.patch("/admin/festivals/canola", json={"hidden": True})
    assert admin.patch("/admin/festivals/canola", json={"hidden": False}).json()["hidden"] is False
    assert admin.get("/festivals/canola").status_code == 200


def test_hidden_local_place_disappears_and_returns(admin):
    admin.patch("/admin/local/olle-1", json={"hidden": True})
    assert "olle-1" not in [p["id"] for p in admin.get("/local/all").json()["items"]]
    assert admin.get("/local/olle-1").status_code == 404
    assert "olle-1" in [p["id"] for p in admin.get("/admin/local").json()["items"]]
    admin.patch("/admin/local/olle-1", json={"hidden": False})
    assert admin.get("/local/olle-1").status_code == 200


def test_festival_search_and_paging(admin):
    data = admin.get("/admin/festivals", params={"q": "canola"}).json()
    assert [f["id"] for f in data["items"]] == ["canola"] and data["total"] == 1
    first = admin.get("/admin/festivals", params={"size": 2}).json()
    assert len(first["items"]) == 2 and first["next_cursor"] == 2 and first["total"] == 3
    assert admin.get("/admin/festivals", params={"q": "없는이름"}).json() == {"items": [], "next_cursor": None, "total": 0}


# ---------------------------------------------------------------- 여행지: 추가 · 수정


def test_add_festival(admin, repo):
    response = admin.post("/admin/festivals", json=NEW_FESTIVAL)
    assert response.status_code == 201
    made = response.json()
    assert made["id"].startswith("admin-") and made["name"] == "새 축제"
    assert made["source"] == "직접 입력" and made["hidden"] is False
    # 일반 목록에도 바로 나옵니다
    assert made["id"] in [f["id"] for f in admin.get("/festivals/all").json()["items"]]


def test_add_space_without_dates(admin):
    body = {**NEW_FESTIVAL, "kind": "space", "start_date": None, "end_date": None}
    assert admin.post("/admin/festivals", json=body).status_code == 201


@pytest.mark.parametrize(
    ("change", "message"),
    [
        ({"name": "   "}, "이름을 적어 주세요."),
        ({"name": None}, "이름을 적어 주세요."),
        ({"lat": 37.56, "lng": 126.97}, "제주 안의 좌표를 넣어 주세요."),   # 서울
        ({"lng": 128.0}, "제주 안의 좌표를 넣어 주세요."),
        ({"region": "서울"}, "지역은 제주시 · 서귀포시 중에서 골라 주세요."),
        ({"kind": "concert"}, "종류를 목록에서 골라 주세요."),
        ({"icon": ""}, "그림 이름을 적어 주세요."),
        ({"start_date": None}, "시작일과 종료일을 넣어 주세요."),
        ({"end_date": "2026-04-30"}, "종료일이 시작일보다 빠를 수 없어요."),
        ({"homepage": "www.example.com"}, "누리집 주소는 http:// 또는 https:// 로 시작해야 해요."),
    ],
)
def test_add_festival_rejects_bad_values(admin, repo, change, message):
    before = len(repo.festivals)
    response = admin.post("/admin/festivals", json={**NEW_FESTIVAL, **change})
    assert response.status_code == 422
    assert response.json()["detail"] == message
    assert len(repo.festivals) == before


def test_update_changes_only_sent_fields(admin, repo):
    before = dict(repo.festivals[0])
    response = admin.patch("/admin/festivals/canola", json={"summary": "새 소개", "homepage": ""})
    assert response.status_code == 200
    after = response.json()
    assert after["summary"] == "새 소개" and after["homepage"] is None
    assert after["name"] == before["name"] and after["lat"] == before["lat"] and after["tags"] == before["tags"]


def test_update_rejects_bad_values(admin, repo):
    bad = [
        ({"name": "  "}, 422, "이름을 적어 주세요."),
        ({"lat": 35.1}, 422, "제주 안의 좌표를 넣어 주세요."),
        ({"end_date": "2026-01-01"}, 422, "종료일이 시작일보다 빠를 수 없어요."),   # 원래 시작일 2026-04-04 와 비교
        ({"name": None}, 422, "빈 값으로는 고칠 수 없어요."),
        ({}, 400, "고칠 내용이 없어요."),
    ]
    for body, status, message in bad:
        response = admin.patch("/admin/festivals/canola", json=body)
        assert (response.status_code, response.json()["detail"]) == (status, message)
    assert repo.festivals[0]["name"] == "canola 이름"


def test_update_unknown_place_404(admin):
    assert admin.patch("/admin/festivals/nope", json={"summary": "x"}).status_code == 404
    assert admin.patch("/admin/local/nope", json={"summary": "x"}).status_code == 404


def test_add_and_update_local(admin):
    made = admin.post("/admin/local", json=NEW_LOCAL).json()
    assert made["section"] == "oreum" and made["id"].startswith("admin-")
    assert admin.post("/admin/local", json={**NEW_LOCAL, "section": "cafe"}).json()["detail"] == "칸을 목록에서 골라 주세요."
    assert admin.post("/admin/local", json={**NEW_LOCAL, "lat": 0}).json()["detail"] == "제주 안의 좌표를 넣어 주세요."
    assert admin.patch(f"/admin/local/{made['id']}", json={"name": "고친 오름"}).json()["name"] == "고친 오름"


# ---------------------------------------------------------------- 후기


def write_review(repo, user_id, place_id, body="좋았어요"):
    return repo.add_review({"user_id": user_id, "kind": "festival", "place_id": place_id, "author": "ab**",
                            "body": body, "emotion": None, "tags": []})


def test_reviews_most_reported_first(admin, repo):
    calm = write_review(repo, MEMBER.id, "canola", "평범한 후기")
    bad = write_review(repo, MEMBER.id, "street-art", "문제 후기")
    repo.add_review_report(bad["id"], "r1")
    repo.add_review_report(bad["id"], "r2")
    data = admin.get("/admin/reviews").json()
    assert [r["id"] for r in data["items"]] == [bad["id"], calm["id"]]
    assert data["items"][0]["report_count"] == 2 and data["items"][0]["user_email"] == MEMBER.email
    assert [r["id"] for r in admin.get("/admin/reviews", params={"q": "평범"}).json()["items"]] == [calm["id"]]


def test_hide_and_unhide_review(admin, repo):
    review = write_review(repo, MEMBER.id, "canola")
    public = {"kind": "festival", "place_id": "canola"}
    assert admin.patch(f"/admin/reviews/{review['id']}", json={"hidden": True}).json()["hidden"] is True
    assert admin.get("/reviews", params=public).json()["total"] == 0
    assert admin.get("/admin/reviews", params={"hidden": "true"}).json()["total"] == 1


def test_unhide_clears_reports(admin, repo):
    """3명 신고로 숨은 후기를 다시 보이면, 신고 기록도 지워 한 명 신고로 바로 다시 숨지 않게 합니다."""
    review = write_review(repo, MEMBER.id, "canola")
    for reporter in ("r1", "r2", "r3"):
        repo.add_review_report(review["id"], reporter)
    repo.hide_review(review["id"])
    shown = admin.patch(f"/admin/reviews/{review['id']}", json={"hidden": False}).json()
    assert shown["hidden"] is False and shown["report_count"] == 0
    assert admin.get("/reviews", params={"kind": "festival", "place_id": "canola"}).json()["total"] == 1


def test_unknown_review_404(admin):
    assert admin.patch("/admin/reviews/999", json={"hidden": True}).status_code == 404
