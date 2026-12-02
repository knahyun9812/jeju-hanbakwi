// 날씨(서버 GET /weather)로 "그날 비 소식이 있는지" 계산합니다. 서버와 같은 규칙(비 · 눈 또는 강수 확률 60% 이상).
// 웹 web/src/lib/weather.ts 와 같습니다.
import '../models/weather.dart';

const rainProbLimit = 60;

bool isRainy(WeatherDay day) => day.icon == 'rain' || day.icon == 'snow' || (day.rainProb ?? 0) >= rainProbLimit;

/// 고른 날들 중 비 소식이 있는 첫 날(지역 · 확률 포함). 예보(4일) 밖이면 모름 → null
({String date, String area, int rainProb})? rainOn(Weather weather, List<String> days) {
  for (final date in days) {
    for (final area in weather.areas) {
      for (final day in area.days) {
        if (day.date == date && isRainy(day)) return (date: date, area: area.area, rainProb: day.rainProb ?? 0);
      }
    }
  }
  return null;
}

/// 오늘 날씨 한 줄: "제주시 맑음 8° ~ 12°" (오늘 예보가 없으면 null)
String? todaySummary(Weather weather, String today) {
  if (weather.areas.isEmpty) return null;
  final area = weather.areas.first;
  for (final day in area.days) {
    if (day.date != today) continue;
    final temp = (day.tempMin != null && day.tempMax != null) ? ' ${day.tempMin!.round()}° ~ ${day.tempMax!.round()}°' : '';
    return '${area.area} ${day.label}$temp';
  }
  return null;
}
