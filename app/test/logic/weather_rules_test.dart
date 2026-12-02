// 웹 web/src/lib/weather.test.ts 와 같은 경우
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/logic/weather_rules.dart';
import 'package:jeju_hanbakwi/models/weather.dart';

void main() {
  WeatherDay day(String date, String icon, int prob, [String label = '맑음']) =>
      WeatherDay(date: date, label: label, icon: icon, tempMin: 7.6, tempMax: 12.4, rainProb: prob);
  final weather = Weather(rainyToday: false, message: '', areas: [
    AreaWeather(area: '제주시', days: [
      day('2026-12-01', 'sun', 2),
      day('2026-12-02', 'cloud', 94, '흐림'),
      day('2026-12-03', 'rain', 96, '비'),
    ]),
    AreaWeather(area: '서귀포시', days: [day('2026-12-01', 'sun', 6), day('2026-12-02', 'cloud', 55, '흐림')]),
  ]);

  test('비 · 눈이거나 강수 확률 60% 이상이면 비 소식', () {
    expect(isRainy(day('d', 'cloud', 60)), isTrue);
    expect(isRainy(day('d', 'sun', 59)), isFalse);
    expect(isRainy(day('d', 'snow', 0)), isTrue);
  });

  test('고른 날 중 비 소식이 있는 첫 날 · 지역 (예보 밖은 모름)', () {
    expect(rainOn(weather, ['2026-12-01']), isNull);
    final rain = rainOn(weather, ['2026-12-01', '2026-12-02'])!;
    expect((rain.date, rain.area, rain.rainProb), ('2026-12-02', '제주시', 94));
    expect(rainOn(weather, ['2026-12-20']), isNull);
  });

  test('오늘 한 줄', () {
    expect(todaySummary(weather, '2026-12-01'), '제주시 맑음 8° ~ 12°');
    expect(todaySummary(weather, '2026-12-30'), isNull);
  });
}
