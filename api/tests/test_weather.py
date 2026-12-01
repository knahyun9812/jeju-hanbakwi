"""제주 날씨 GET /weather (Open-Meteo 는 가짜로 바꿔 끼움), 실내 · 야외 칸."""

import main
from routers.weather import get_weather_fetcher
from services import weather as weather_service
from services.festivals import to_festival
from tests.fakes import make_festival_row


def daily(codes, probs, start="2026-12-01"):
    dates = [f"2026-12-0{i + 1}" for i in range(len(codes))]
    return {"time": dates, "weather_code": codes, "temperature_2m_min": [8.0] * len(codes),
            "temperature_2m_max": [12.5] * len(codes), "precipitation_probability_max": probs}


def use_fake(fetch):
    weather_service._cache.update(at=0.0, value=None)   # 테스트마다 기억을 비움
    main.app.dependency_overrides[get_weather_fetcher] = lambda: fetch


def test_weather_rainy_today(client):
    use_fake(lambda lat, lng: daily([61, 3, 0, 0], [80, 20, 0, 10]))
    body = client.get("/weather").json()
    assert body["rainy_today"] is True and "실내" in body["message"]
    assert [a["area"] for a in body["areas"]] == ["제주시", "서귀포시"]
    day = body["areas"][0]["days"][0]
    assert day == {"date": "2026-12-01", "label": "비", "icon": "rain", "temp_min": 8.0, "temp_max": 12.5, "rain_prob": 80}
    assert len(body["areas"][0]["days"]) == 4


def test_weather_clear_and_probability_rule(client):
    use_fake(lambda lat, lng: daily([0, 0, 0, 0], [10, 0, 0, 0]))
    assert client.get("/weather").json()["rainy_today"] is False
    assert weather_service.is_rainy({"icon": "cloud", "rain_prob": 70})   # 흐려도 확률이 높으면 비 소식
    assert weather_service.code_label(73) == ("눈", "snow") and weather_service.code_label(45) == ("안개", "fog")


def test_weather_service_down_is_503(client):
    def broken(lat, lng):
        raise TimeoutError
    use_fake(broken)
    assert client.get("/weather").status_code == 503


def test_weather_is_cached_for_30_minutes():
    calls = []
    weather_service._cache.update(at=0.0, value=None)
    fetch = lambda lat, lng: calls.append(1) or daily([0, 0, 0, 0], [0, 0, 0, 0])
    weather_service.get_weather(fetch, now=lambda: 1000.0)
    weather_service.get_weather(fetch, now=lambda: 1000.0 + 29 * 60)
    assert len(calls) == 2                       # 두 지역을 한 번씩만
    weather_service.get_weather(fetch, now=lambda: 1000.0 + 31 * 60)
    assert len(calls) == 4                       # 30분이 지나면 다시


def test_festival_indoor_field():
    row = make_festival_row("e", "exhibition", "2026-12-01", "2026-12-05", [])
    assert to_festival({**row, "indoor": True})["indoor"] is True
    assert to_festival(row)["indoor"] is None    # 모름
