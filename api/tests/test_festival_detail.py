"""문화생활 상세: GET /festivals/{id} (공식 정보 · 데이터 꿀팁 · 장소 안내), GET /festivals/{id}/ai-tips."""

import json

import main
from config import settings
from routers.festivals import get_ai_asker
from services.ai_tips import build_prompt, parse_tips
from services.festival_detail import data_tips, info_items, venue_of
from services.festivals import to_festival
from tests.fakes import make_festival_row


def culture(fid, kind, start, end, place="제주문예회관 대극장", highlights=("시간 19:30", "무료")):
    row = make_festival_row(fid, kind, start, end, [])
    row.update(place=place, highlights=list(highlights), summary="합창단 주최 공연")
    return to_festival(row)


# ---------------------------------------------------------------- 주소

def test_detail_has_info_tips_and_404(client):
    body = client.get("/festivals/canola").json()
    assert body["id"] == "canola"
    assert {"info", "tips", "venue"} <= set(body)
    assert body["info"][0]["label"] == "올해 개최"
    assert "2026년엔 4.4 ~ 4.5에 열렸어요" in body["tips"][0]
    assert client.get("/festivals/nope").status_code == 404
    assert client.get("/festivals/nope/ai-tips").status_code == 404


def test_ai_tips_unavailable_without_key(client):
    assert client.get("/festivals/canola/ai-tips").json() == {"tips": [], "status": "unavailable", "model": ""}


def test_ai_tips_asks_once_then_cached(client, repo, monkeypatch):
    monkeypatch.setattr(settings, "gemini_api_key", "test-key")
    calls = []

    def fake_ask(prompt, key, model):
        calls.append(prompt)
        return json.dumps(["이른 시간에 가면 덜 붐벼요.", "공식 안내에서 날짜를 확인하세요."], ensure_ascii=False)

    main.app.dependency_overrides[get_ai_asker] = lambda: fake_ask
    first = client.get("/festivals/canola/ai-tips").json()
    second = client.get("/festivals/canola/ai-tips").json()
    assert first["status"] == "ok" and len(first["tips"]) == 2
    assert second["status"] == "cached" and second["tips"] == first["tips"]
    assert len(calls) == 1                       # 두 번째는 저장한 것을 씀
    assert "공식 정보" in calls[0] and "지어내지 마" in calls[0]


def test_ai_tips_failure_is_unavailable(client, monkeypatch):
    monkeypatch.setattr(settings, "gemini_api_key", "test-key")

    def broken(prompt, key, model):
        raise TimeoutError

    main.app.dependency_overrides[get_ai_asker] = lambda: broken
    body = client.get("/festivals/canola/ai-tips").json()
    assert body["status"] == "unavailable" and body["tips"] == []


# ---------------------------------------------------------------- 계산

def test_info_items_for_performance():
    labels = {i["label"]: i["value"] for i in info_items(culture("p", "performance", "2026-12-08", "2026-12-08"))}
    assert labels["기간"] == "2026년 12.8"
    assert labels["시간"] == "19:30" and labels["요금"] == "무료"
    assert labels["장소"].endswith("제주문예회관 대극장")


def test_data_tips_for_performance_with_same_venue_events():
    show = culture("p", "performance", "2026-12-08", "2026-12-08")
    others = [
        culture("e1", "exhibition", "2026-12-05", "2026-12-10", place="제주문예회관 제1전시실"),
        culture("p2", "performance", "2026-12-08", "2026-12-08", place="제주문예회관 소극장"),
        culture("far", "performance", "2027-02-01", "2027-02-01"),            # 기간이 안 겹침
        culture("stone", "exhibition", "2026-12-01", "2026-12-31", place="제주돌문화공원 기획전시"),  # 다른 장소
    ]
    tips = data_tips(show, [show, *others], "2026-12-01")
    assert tips[0] == "7일 뒤(12.8)에 시작해요."
    assert "하루만 하는 공연이에요. 날짜와 시간을 꼭 확인하세요." in tips
    assert "무료로 볼 수 있어요." in tips
    assert "같은 기간 제주문예회관에서 전시 1건 · 공연 1건도 열려요. 함께 둘러보세요." in tips


def test_data_tips_open_and_last_day_and_sample_popup():
    show = culture("e", "exhibition", "2026-11-28", "2026-12-03", highlights=("5,000원",))
    assert data_tips(show, [show], "2026-12-01")[0] == "지금 열려 있어요. 끝나기 2일 전이에요."
    assert data_tips(show, [show], "2026-12-03")[0] == "오늘이 마지막 날이에요."
    popup = to_festival(make_festival_row("pop", "popup", "2026-12-20", "2027-01-10", []))
    assert any("샘플" in t for t in data_tips(popup, [popup], "2026-12-01"))


def test_venue_guides_only_known_places():
    assert venue_of("제주문예회관 제2전시실")["address"].endswith("동광로 69 (일도이동)")
    assert "월요일" in " ".join(venue_of("제주돌문화공원 기획전시")["notes"])
    assert venue_of("어딘가") is None


def test_prompt_and_parse():
    detail = {"id": "x", "name": "정기연주회", "kind": "performance",
              "info": [{"label": "기간", "value": "2026년 12.8"}], "venue": None}
    assert "정기연주회" in build_prompt(detail) and "2026년 12.8" in build_prompt(detail)
    assert parse_tips('["a", " b  c ", 3, ""]') == ["a", "b c"]
    assert parse_tips("not json") == [] and parse_tips('{"a": 1}') == []
    assert len(parse_tips(json.dumps(["x" * 200] * 5))[0]) == 90


def test_one_day_festival_tip_has_one_date():
    swim = to_festival(make_festival_row("swim", "festival", "2026-01-01", "2026-01-01", []))
    assert data_tips(swim, [swim], "2026-12-01")[0].startswith("2026년엔 1.1에 열렸어요.")


# ---------------------------------------------------------------- 넣을 데이터: AI 꿀팁 seed

def test_ai_tips_seed_matches_all_events():
    import re
    from pathlib import Path

    root = Path(__file__).parents[2] / "supabase"
    event_ids = set()
    for name in ("seed_festivals.sql", "seed_popups.sql", "seed_culture.sql", "seed_sports.sql"):
        event_ids |= set(re.findall(r"^  \('([^']+)'", (root / name).read_text(encoding="utf-8"), re.M))
    rows = re.findall(r"^  \('([^']+)', array\[(.*)\]::text\[\]", (root / "seed_ai_tips.sql").read_text(encoding="utf-8"), re.M)
    assert {fid for fid, _ in rows} == event_ids          # 모든 행사에 꿀팁, 없는 행사는 없음
    for fid, array in rows:
        tips = re.findall(r"'((?:[^']|'')*)'", array)
        assert len(tips) == 3, fid
        assert all(0 < len(t) <= 90 for t in tips), fid   # 화면에서 잘리지 않을 길이
        assert not any("후기" in t for t in tips), fid      # 방문 후기처럼 쓰지 않음


def test_sport_is_annual_like_festival():
    walk = to_festival(make_festival_row("walk", "sport", "2026-03-28", "2026-03-29", []))
    assert walk["dates"] is None and walk["last_held"] == {"start": "2026-03-28", "end": "2026-03-29"}
    assert info_items(walk)[0]["label"] == "올해 개최"
    tips = data_tips(walk, [walk], "2026-03-02")
    assert tips[0].startswith("2026년엔 3.28 ~ 3.29에 열렸어요.") and "이번 달에 열리는 스포츠예요." in tips


def test_sports_seed_rows():
    import re
    from pathlib import Path

    sql = (Path(__file__).parents[2] / "supabase" / "seed_sports.sql").read_text(encoding="utf-8")
    rows = [line for line in sql.splitlines() if line.startswith("  ('")]
    assert len(rows) == 2
    for line in rows:
        assert "'sport', '공공데이터'" in line and line.rstrip(",").endswith("false)"), line[:40]   # 스포츠 · 야외
        lat, lng = map(float, re.search(r"'서귀포시', '[^']*', ([\d.]+), ([\d.]+)", line).groups())
        assert 33.1 < lat < 33.6 and 126.1 < lng < 127.0
    assert "update public.festivals set kind = 'sport' where id = 'penguin-swim'" in sql


def test_space_detail_says_always_open():
    from services.festival_detail import data_tips, info_items
    row = {**make_festival_row("book", "space", None, None, []), "highlights": ["쉬는 날 매주 월요일"]}
    space = to_festival(row)
    items = info_items(space)
    assert items[0] == {"label": "운영", "value": "상시 운영"}
    assert {"label": "쉬는 날", "value": "매주 월요일"} in items
    assert data_tips(space, [], "2026-12-02") == [
        "기간이 정해진 행사가 아니라 늘 운영하는 곳이에요. 쉬는 날 · 여는 시간은 바뀔 수 있으니 가기 전에 공식 안내로 확인하세요."
    ]
