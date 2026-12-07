"""방문 후기 (docs/api.md 「후기」). 진짜 Supabase 대신 가짜 DB, 로그인은 dependency_overrides 로 흉내 냅니다."""

import pytest

import main
from auth import get_current_user, get_optional_user
from schemas import User
from services.reviews import author_name, clean_tags, has_banned_word

NEW = {"kind": "festival", "place_id": "canola", "body": "유채꽃이 곱닥했어요", "emotion": "love", "tags": ["곱닥하다"]}


def login_as(user_id, email="abcd@example.com"):
    """로그인한 사람을 바꿉니다. 보기 주소(get_optional_user)도 같은 사람으로 봅니다."""
    user = User(id=user_id, email=email)
    main.app.dependency_overrides[get_current_user] = lambda: user
    main.app.dependency_overrides[get_optional_user] = lambda: user


def logout():
    main.app.dependency_overrides.pop(get_current_user, None)
    main.app.dependency_overrides[get_optional_user] = lambda: None


@pytest.fixture
def login(client):
    login_as("u1")
    return client


def write(client, **change):
    return client.post("/reviews", json={**NEW, **change})


# ---------------------------------------------------------------- 보기 · 선택지


def test_options_has_emotions_and_jeju_tags(client):
    data = client.get("/reviews/options").json()
    assert [e["key"] for e in data["emotions"]] == ["love", "joy", "wow", "moved", "calm"]
    words = [t["word"] for t in data["tags"]]
    assert "지꺼지다" in words and "폭삭 속았수다" in words and len(words) == 10
    assert all(t["meaning"] for t in data["tags"])
    assert data["max_length"] == 300 and data["max_tags"] == 5


def test_list_is_open_without_login(client):
    logout()
    data = client.get("/reviews", params={"kind": "festival", "place_id": "canola"}).json()
    assert data == {"items": [], "next_cursor": None, "total": 0, "emotions": {}, "tags": {}}


def test_list_needs_kind_and_place(client):
    assert client.get("/reviews", params={"kind": "spot", "place_id": "canola"}).status_code == 422
    assert client.get("/reviews", params={"kind": "festival"}).status_code == 422


# ---------------------------------------------------------------- 쓰기


def test_write_needs_login(client):
    assert write(client).status_code == 401


def test_write_and_list_newest_first_with_counts(login):
    first = write(login)
    assert first.status_code == 201
    review = first.json()
    assert review["author"] == "ab**" and review["mine"] is True and review["edited"] is False
    assert "user_id" not in review   # 사용자 ID 는 화면에 내보내지 않음

    login_as("u2", "zz@example.com")
    write(login, body="또 오고 싶어요", emotion="joy", tags=["또 오쿠다", "곱닥하다"])

    data = login.get("/reviews", params={"kind": "festival", "place_id": "canola"}).json()
    assert [r["body"] for r in data["items"]] == ["또 오고 싶어요", "유채꽃이 곱닥했어요"]
    assert [r["mine"] for r in data["items"]] == [True, False]
    assert data["emotions"] == {"love": 1, "joy": 1}
    assert data["tags"] == {"곱닥하다": 2, "또 오쿠다": 1}


def test_list_mine_false_without_login(login):
    write(login)
    logout()
    item = login.get("/reviews", params={"kind": "festival", "place_id": "canola"}).json()["items"][0]
    assert item["mine"] is False


def test_write_local_place(login):
    assert write(login, kind="local", place_id="olle-2").status_code == 201


def test_unknown_place_is_404(login):
    assert write(login, place_id="no-such").status_code == 404
    assert write(login, kind="local", place_id="canola").status_code == 404   # 문화생활 id 를 특별한 제주로


def test_one_review_per_person_per_place(login):
    assert write(login).status_code == 201
    assert write(login, body="두 번째").status_code == 409


def test_body_length_is_checked(login):
    assert write(login, body="   ").status_code == 422
    assert write(login, body="가" * 301).status_code == 422
    assert write(login, body="  가" * 1 + "  ").json()["body"] == "가"


def test_emotion_must_be_in_list_or_none(login):
    assert write(login, emotion="angry").status_code == 422
    assert write(login, emotion=None).json()["emotion"] is None


def test_tags_are_cleaned(login):
    tags = ["지꺼지다", "모르는말", "지꺼지다", "곱닥하다", "코시롱하다", "좋아마씨", "아꼽다", "고맙수다"]
    assert write(login, tags=tags).json()["tags"] == ["지꺼지다", "곱닥하다", "코시롱하다", "좋아마씨", "아꼽다"]


def test_banned_word_is_not_saved(login, repo):
    response = write(login, body="이거 시 발 별로")
    assert response.status_code == 400
    assert response.json()["detail"] == "고운 말로 다시 써 주세요."
    assert repo.reviews == []


# ---------------------------------------------------------------- 고치기 · 지우기 (내 글만)


def test_edit_my_review(login):
    review_id = write(login).json()["id"]
    response = login.patch(f"/reviews/{review_id}", json={"body": "다시 보니 더 좋아요", "emotion": "moved", "tags": ["하영 좋수다"]})
    assert response.status_code == 200
    data = response.json()
    assert data["body"] == "다시 보니 더 좋아요" and data["emotion"] == "moved" and data["tags"] == ["하영 좋수다"]
    assert data["edited"] is True


def test_cannot_edit_or_delete_others(login, repo):
    review_id = write(login).json()["id"]
    login_as("u2")
    assert login.patch(f"/reviews/{review_id}", json={"body": "남의 글"}).status_code == 404
    assert login.delete(f"/reviews/{review_id}").status_code == 404
    assert repo.reviews[0]["body"] == NEW["body"]


def test_edit_checks_banned_word(login):
    review_id = write(login).json()["id"]
    assert login.patch(f"/reviews/{review_id}", json={"body": "병신"}).status_code == 400


def test_delete_my_review(login, repo):
    review_id = write(login).json()["id"]
    assert login.delete(f"/reviews/{review_id}").status_code == 204
    assert repo.reviews == []
    assert login.delete(f"/reviews/{review_id}").status_code == 404


# ---------------------------------------------------------------- 신고


def test_three_different_reporters_hide(login):
    review_id = write(login).json()["id"]
    for i, reporter in enumerate(["u2", "u3", "u2", "u4"]):
        login_as(reporter)
        result = login.post(f"/reviews/{review_id}/report")
        if i < 3:
            # 같은 사람(u2)이 두 번 해도 한 번으로 셈 → 세 번째 요청까지는 아직 2명
            assert result.json() == {"hidden": False}
        else:
            assert result.json() == {"hidden": True}
    assert login.get("/reviews", params={"kind": "festival", "place_id": "canola"}).json()["total"] == 0
    assert login.post(f"/reviews/{review_id}/report").status_code == 404


def test_cannot_report_my_review(login):
    review_id = write(login).json()["id"]
    assert login.post(f"/reviews/{review_id}/report").status_code == 400


def test_report_needs_login(client):
    logout()
    assert client.post("/reviews/1/report").status_code == 401


# ---------------------------------------------------------------- 순수 함수


def test_author_name_hides_email():
    assert author_name("abcd@example.com") == "ab**"
    assert author_name("a@x.com") == "a**"
    assert author_name(None) == "익명**"


def test_clean_tags_strips_and_limits():
    assert clean_tags([" 아꼽다 ", "x"]) == ["아꼽다"]


def test_has_banned_word_ignores_spaces():
    assert has_banned_word("지 랄")
    assert not has_banned_word("지꺼지다 곱닥하다")


# ---------------------------------------------------------------- DB 가 꺼졌거나 표가 없을 때


def test_db_problem_is_503_not_empty(login, repo, monkeypatch):
    """「후기 없음」(200, 빈 목록)과 「서버 문제」(503)를 화면이 구분할 수 있어야 합니다."""
    def broken(*args, **kwargs):
        raise ConnectionError("DB 꺼짐")

    monkeypatch.setattr(repo, "list_reviews", broken)
    monkeypatch.setattr(repo, "find_my_review", broken)
    response = login.get("/reviews", params={"kind": "festival", "place_id": "canola"})
    assert response.status_code == 503
    assert "다시 시도" in response.json()["detail"]
    assert write(login).status_code == 503


def test_client_fails_fast(monkeypatch):
    """DB 가 꺼져 있을 때 20초 넘게 매달리지 않도록: 다시 시도 끔 · 10초 제한."""
    import repo as repo_module
    from config import settings

    captured = {}
    monkeypatch.setattr(settings, "supabase_url", "http://localhost:1")
    monkeypatch.setattr(settings, "supabase_service_role_key", "test")
    monkeypatch.setattr(repo_module, "create_client", lambda url, key, options: captured.setdefault("o", options))
    repo_module.get_client.cache_clear()
    try:
        repo_module.get_client()
    finally:
        repo_module.get_client.cache_clear()
    assert captured["o"].postgrest_client_retry is False
    assert captured["o"].postgrest_client_timeout == 10
