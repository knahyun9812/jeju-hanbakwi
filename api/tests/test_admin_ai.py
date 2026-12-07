"""관리자 AI 입력 (docs/api.md 「AI 에 시키기」). 진짜 Gemini 대신 정해 둔 답을 돌려주는 가짜를 씁니다."""

import json

import pytest

import main
from config import settings
from routers.admin import get_admin_ai_asker
from services import admin_ai
from tests.test_admin import MEMBER, admin, login_as  # noqa: F401 — admin 은 fixture

NEW_FEST = {
    "kind": "festival", "name": "성산 일출축제", "region": "서귀포시", "lat": 33.46, "lng": 126.94,
    "start_date": "2027-01-01", "end_date": "2026-12-31", "icon": "sun",
}


def fake_ai(monkeypatch, answer):
    """가짜 Gemini. answer 가 dict 면 JSON 글자로, 예외면 던집니다. 받은 프롬프트를 asked 에 모읍니다."""
    asked = []

    def ask(prompt, api_key, model):
        asked.append(prompt)
        if isinstance(answer, Exception):
            raise answer
        return answer if isinstance(answer, str) else json.dumps(answer, ensure_ascii=False)

    monkeypatch.setattr(settings, "gemini_api_key", "test-key")
    main.app.dependency_overrides[get_admin_ai_asker] = lambda: ask
    return asked


def plan(client, command="해 줘"):
    response = client.post("/admin/ai/plan", json={"command": command})
    assert response.status_code == 200
    return response.json()


# ---------------------------------------------------------------- 문지기

@pytest.mark.parametrize(("url", "body"), [
    ("/admin/ai/plan", {"command": "숨겨 줘"}),
    ("/admin/ai/apply", {"actions": [{"op": "hide", "resource": "local", "id": "olle-1"}]}),
])
def test_member_cannot_use_ai(client, repo, monkeypatch, url, body):
    monkeypatch.setattr(settings, "admin_emails", ["boss@example.com"])
    login_as(MEMBER)
    assert client.post(url, json=body).status_code == 403
    assert repo.local_places[2]["hidden"] is False


# ---------------------------------------------------------------- 미리보기 (DB 는 그대로)

def test_add_preview_checks_values_and_does_not_write(admin, repo, monkeypatch):
    asked = fake_ai(monkeypatch, {"summary": "추가할게요.", "actions": [
        {"op": "add", "resource": "festivals", "fields": NEW_FEST},
    ]})
    body = plan(admin, "성산 일출축제 추가해 줘")
    assert "성산 일출축제 추가해 줘" in asked[0]
    action = body["actions"][0]
    assert body["status"] == "ok" and action["op"] == "add" and action["id"] is None
    assert action["fields"]["icon"] == "flower"            # 목록에 없는 그림 → 종류의 기본 그림
    assert action["error"] == "종료일이 시작일보다 빠를 수 없어요."   # 같은 검사를 거침
    assert set(action["check"]) == {"lat", "lng", "start_date", "end_date"}
    assert len(repo.festivals) == 3                       # DB 는 바뀌지 않음


def test_add_outside_jeju_is_flagged(admin, monkeypatch):
    fake_ai(monkeypatch, {"summary": "", "actions": [
        {"op": "add", "resource": "local", "fields": {"section": "oreum", "name": "가짜 오름", "region": "제주시",
                                                       "lat": 37.5, "lng": 127.0}},
    ]})
    assert plan(admin)["actions"][0]["error"] == "제주 안의 좌표를 넣어 주세요."


def test_update_finds_target_in_db_and_shows_before(admin, repo, monkeypatch):
    fake_ai(monkeypatch, {"summary": "", "actions": [
        {"op": "update", "resource": "local", "target": "올레 1코스", "id": "made-up",
         "fields": {"summary": "새 소개", "region": "제주시", "nope": 1}},
    ]})
    action = plan(admin)["actions"][0]
    assert action["id"] == "olle-1"                      # AI 가 지어낸 id 는 쓰지 않음
    assert action["fields"] == {"summary": "새 소개"}      # 같은 값 · 모르는 칸은 뺌
    assert action["before"] == {"summary": "소개"}
    assert action["error"] is None
    assert repo.local_places[2]["summary"] == "소개"


def test_unknown_or_ambiguous_target(admin, monkeypatch):
    fake_ai(monkeypatch, {"summary": "", "actions": [
        {"op": "hide", "resource": "local", "target": "없는 곳"},
        {"op": "hide", "resource": "local", "target": "올레"},   # 올레 1코스 · 2코스 둘 다 맞음
    ]})
    errors = [a["error"] for a in plan(admin)["actions"]]
    assert errors == ["그런 곳을 찾지 못했어요.", "이름이 같은 곳이 여러 개예요. 더 정확한 이름을 적어 주세요."]


def test_hide_already_hidden_is_flagged(admin, repo, monkeypatch):
    repo.local_places[0]["hidden"] = True
    fake_ai(monkeypatch, {"summary": "", "actions": [{"op": "hide", "resource": "local", "target": "삼성혈"}]})
    assert plan(admin)["actions"][0]["error"] == "이미 숨겨져 있어요."


def test_dedupe_is_decided_by_server(admin, repo, monkeypatch):
    repo.local_places.append({**repo.local_places[0], "id": "myth-b", "name": "삼성 혈"})   # 빈칸만 다름
    repo.local_places.append({**repo.local_places[0], "id": "myth-c", "name": "삼성혈", "hidden": True})  # 이미 숨김
    fake_ai(monkeypatch, {"summary": "", "actions": [{"op": "dedupe", "resource": "local", "target": ""}]})
    actions = plan(admin)["actions"]
    assert [(a["op"], a["id"]) for a in actions] == [("hide", "myth-a")]   # 이름 · id 순 맨 앞(삼성 혈)을 남김
    assert "myth-b" in actions[0]["reason"]


def test_disallowed_work_is_dropped(admin, monkeypatch):
    fake_ai(monkeypatch, {"summary": "후기는 할 수 없어요.", "actions": [
        {"op": "delete", "resource": "local", "target": "삼성혈"},
        {"op": "hide", "resource": "reviews", "target": "1"},
    ]})
    body = plan(admin)
    assert body == {"status": "empty", "summary": "후기는 할 수 없어요.", "actions": []}


@pytest.mark.parametrize("answer", [RuntimeError("boom"), "이상한 답", '{"actions": "x"}'])
def test_ai_failure_is_unavailable(admin, monkeypatch, answer):
    fake_ai(monkeypatch, answer)
    body = plan(admin)
    assert body["status"] == "unavailable" and body["actions"] == []


def test_no_key_is_unavailable(admin):
    assert plan(admin)["status"] == "unavailable"


def test_parse_plan_reads_json_inside_text():
    summary, actions = admin_ai.parse_plan('```json\n{"summary": " 네 ", "actions": [{"op": "add"}, 3]}\n```')
    assert summary == "네" and actions == [{"op": "add"}]


# ---------------------------------------------------------------- 적용

def test_apply_add_update_hide(admin, repo):
    good = {**NEW_FEST, "end_date": "2027-01-02"}
    response = admin.post("/admin/ai/apply", json={"actions": [
        {"op": "add", "resource": "festivals", "fields": good},
        {"op": "update", "resource": "local", "id": "olle-1", "fields": {"summary": "새 소개"}},
        {"op": "hide", "resource": "local", "id": "myth-a"},
    ]})
    assert response.status_code == 200
    results = response.json()["results"]
    assert [r["ok"] for r in results] == [True, True, True]
    added = repo.festivals[-1]
    assert added["source"] == "AI 입력" and added["id"].startswith("admin-") and added["icon"] == "flower"
    assert repo.local_places[2]["summary"] == "새 소개"
    assert repo.local_places[0]["hidden"] is True


def test_apply_checks_again_and_keeps_going(admin, repo):
    """미리보기를 거치지 않고 손댄 요청도 같은 검사로 막고, 나머지 줄은 적용합니다."""
    results = admin.post("/admin/ai/apply", json={"actions": [
        {"op": "add", "resource": "festivals", "fields": NEW_FEST},          # 날짜 순서 틀림
        {"op": "hide", "resource": "local", "id": "nope"},
        {"op": "update", "resource": "local", "id": "olle-1", "fields": {"lat": 40.0}},
        {"op": "show", "resource": "local"},
        {"op": "hide", "resource": "local", "id": "olle-2"},
    ]}).json()["results"]
    assert [r["error"] for r in results] == [
        "종료일이 시작일보다 빠를 수 없어요.", "그런 곳이 없어요.", "제주 안의 좌표를 넣어 주세요.",
        "고칠 곳이 정해지지 않았어요.", None,
    ]
    assert len(repo.festivals) == 3 and repo.local_places[2]["lat"] == 33.5
    assert repo.local_places[1]["hidden"] is True


def test_apply_limits(admin):
    assert admin.post("/admin/ai/apply", json={"actions": []}).status_code == 422
    too_many = [{"op": "hide", "resource": "local", "id": "olle-1"}] * 21
    assert admin.post("/admin/ai/apply", json={"actions": too_many}).status_code == 422
    assert admin.post("/admin/ai/apply", json={"actions": [{"op": "delete", "resource": "local", "id": "x"}]}).status_code == 422
