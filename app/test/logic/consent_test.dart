import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/logic/consent.dart';

void main() {
  test('저장한 기록은 지금 버전 동의로 읽힌다(웹과 같은 모양)', () {
    final raw = consentRecord(DateTime.utc(2026, 12, 4, 1));
    expect(jsonDecode(raw), {'version': consentVersion, 'agreedAt': '2026-12-04T01:00:00.000Z'});
    expect(hasConsent(raw), isTrue);
  });

  test('없거나 깨진 기록은 동의 안 함', () {
    for (final raw in [null, '', '{깨짐', '[]', 'null']) {
      expect(hasConsent(raw), isFalse, reason: '$raw');
    }
  });

  test('예전 버전 동의는 다시 묻는다', () {
    expect(hasConsent(jsonEncode({'version': '2020-01-01'})), isFalse);
    // 후기를 받는 항목에 더하기 전(웹과 같은 2026-12-04) 동의도 다시 묻습니다.
    expect(hasConsent(jsonEncode({'version': '2026-12-04', 'agreedAt': '2026-12-04T01:00:00.000Z'})), isFalse);
  });
}
