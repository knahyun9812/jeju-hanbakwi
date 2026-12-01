"""제주시 · 서귀포시 오늘부터 4일 날씨 (Open-Meteo, 키 필요 없음) → docs/api.md 의 GET /weather 모양.

화면은 날씨 서비스를 직접 부르지 않고 이 주소만 부릅니다(AGENTS.md). 비 소식이 있으면 실내 행사를 추천합니다.
같은 답을 30분 동안 기억해 두어, 방문자가 많아도 날씨 서비스를 자주 부르지 않습니다.
"""

import time

import httpx

URL = "https://api.open-meteo.com/v1/forecast"
AREAS = {"제주시": (33.4996, 126.5312), "서귀포시": (33.2541, 126.5600)}
DAYS = 4
RAIN_PROB = 60  # 강수 확률이 이 값 이상이면 "비 소식"
CACHE_SECONDS = 30 * 60

# WMO 날씨 코드 → (글, 아이콘). https://open-meteo.com/en/docs 의 표를 묶은 것
def code_label(code: int) -> tuple[str, str]:
    if code in (0, 1):
        return "맑음", "sun"
    if code in (2, 3):
        return "흐림", "cloud"
    if code in (45, 48):
        return "안개", "fog"
    if code in (71, 73, 75, 77, 85, 86):
        return "눈", "snow"
    return "비", "rain"  # 51~67 이슬비 · 비, 80~82 소나기, 95~99 뇌우


def fetch_area(lat: float, lng: float) -> dict:
    """Open-Meteo 에 한 지역을 묻습니다. 실패하면 예외."""
    response = httpx.get(
        URL,
        params={
            "latitude": lat,
            "longitude": lng,
            "daily": "weather_code,temperature_2m_min,temperature_2m_max,precipitation_probability_max",
            "timezone": "Asia/Seoul",
            "forecast_days": DAYS,
        },
        timeout=10,
    )
    response.raise_for_status()
    return response.json()["daily"]


def to_days(daily: dict) -> list[dict]:
    days = []
    for i, day in enumerate(daily["time"][:DAYS]):
        label, icon = code_label(int(daily["weather_code"][i]))
        prob = daily["precipitation_probability_max"][i]
        days.append({
            "date": day,
            "label": label,
            "icon": icon,
            "temp_min": daily["temperature_2m_min"][i],
            "temp_max": daily["temperature_2m_max"][i],
            "rain_prob": prob if prob is not None else 0,
        })
    return days


def is_rainy(day: dict) -> bool:
    return day["icon"] in ("rain", "snow") or day["rain_prob"] >= RAIN_PROB


def build(fetch=fetch_area) -> dict:
    areas = [{"area": name, "days": to_days(fetch(lat, lng))} for name, (lat, lng) in AREAS.items()]
    rainy_today = any(is_rainy(a["days"][0]) for a in areas if a["days"])
    message = (
        "오늘 제주는 비 소식이 있어요. 실내 전시 · 공연을 추천해요."
        if rainy_today
        else "오늘 제주는 비 소식이 없어요. 야외 축제와 산책도 좋아요."
    )
    return {"rainy_today": rainy_today, "message": message, "areas": areas}


_cache: dict = {"at": 0.0, "value": None}


def get_weather(fetch=fetch_area, now=time.time) -> dict:
    """30분 안에 받은 답이 있으면 그것을, 없으면 새로 받습니다. 날씨 서비스가 실패하면 예외(주소가 503 으로)."""
    if _cache["value"] is not None and now() - _cache["at"] < CACHE_SECONDS:
        return _cache["value"]
    value = build(fetch)
    _cache.update(at=now(), value=value)
    return value
