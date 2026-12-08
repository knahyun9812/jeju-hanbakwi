"""주소별 동작. docs/api.md 의 약속을 지키는지 확인합니다."""


def test_health_and_meta(client):
    assert client.get("/health").json() == {"status": "ok"}
    meta = client.get("/meta").json()
    assert "바다" in meta["themes"]
    assert meta["areas"] == ["제주시", "서귀포시", "동부", "서부"]
    assert "쇼핑" in meta["categories"]


# ---------------------------------------------------------------- 관광지

def test_spots_default_page(client):
    body = client.get("/spots").json()
    assert body["next_cursor"] is None  # 12곳이라 첫 묶음(20)에 다 들어감
    assert len(body["items"]) == 12
    assert body["total"] == 12
    first = body["items"][0]
    assert set(first) == {"id", "title", "category", "area", "address", "lat", "lng", "image_url", "image_credit", "image_source_url", "overview", "one_liner", "theme_tags", "indoor"}


def test_spots_cursor_walks_all_without_overlap(client):
    """cursor 없이 시작해 next_cursor 를 그대로 넘기면 끝까지 겹침 · 빠짐 없이 12곳"""
    seen, cursor, calls = [], None, 0
    while True:
        params = {"size": 5} | ({"cursor": cursor} if cursor is not None else {})
        body = client.get("/spots", params=params).json()
        seen += [s["id"] for s in body["items"]]
        cursor, calls = body["next_cursor"], calls + 1
        if cursor is None:
            break
    assert seen == list(range(1, 13)) and calls == 3
    assert body["total"] == 12


def test_spots_bad_query_is_rejected(client):
    assert client.get("/spots", params={"size": 0}).status_code == 422
    assert client.get("/spots", params={"size": 51}).status_code == 422
    assert client.get("/spots", params={"cursor": -1}).status_code == 422


def test_spot_detail_and_404(client):
    assert client.get("/spots/1").json()["title"] == "성산일출봉"
    missing = client.get("/spots/9999")
    assert missing.status_code == 404
    assert "detail" in missing.json()


def test_docs_hidden_on_deploy():
    """배포 서버(show=False)에서는 주소 설명서 셋 다 꺼져서 404 가 됩니다. 로컬(True)은 그대로 켜짐."""
    from fastapi import FastAPI
    from fastapi.testclient import TestClient

    import main

    assert main.docs_urls(True)["docs_url"] == "/docs"
    hidden = TestClient(FastAPI(**main.docs_urls(False)))
    for path in ("/docs", "/redoc", "/openapi.json"):
        assert hidden.get(path).status_code == 404


def test_docs_shown_locally(client):
    # 테스트 · 로컬에는 VERCEL 이 없어서 켜져 있어야 합니다(개발할 때 주소를 눌러 보는 화면)
    assert client.get("/openapi.json").status_code == 200
