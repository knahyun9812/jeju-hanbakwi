"""제주 날씨 주소: GET /weather (제주시 · 서귀포시 오늘부터 4일). 누구나 볼 수 있습니다.

비 소식이 있으면 화면이 실내 전시 · 공연을 추천합니다. 계산은 services/weather.py 에 있습니다.
"""

from fastapi import APIRouter, Depends, HTTPException

from schemas import Weather
from services import weather as weather_service

router = APIRouter(tags=["날씨"])


def get_weather_fetcher():
    """날씨 서비스에 묻는 함수. 테스트에서는 가짜로 바꿔 끼웁니다(진짜 Open-Meteo 를 부르지 않게)."""
    return weather_service.fetch_area


@router.get("/weather", response_model=Weather)
def get_weather(fetch=Depends(get_weather_fetcher)):
    try:
        return weather_service.get_weather(fetch)
    except Exception:  # noqa: BLE001 — 날씨가 없어도 다른 화면은 그대로 동작해야 합니다
        raise HTTPException(status_code=503, detail="날씨 정보를 잠시 가져오지 못했어요")
