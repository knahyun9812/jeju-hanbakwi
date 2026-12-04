// 개인정보 수집 · 이용 동의 기록. 웹 web/src/lib/consent.ts 와 같은 규칙 · 같은 저장 모양입니다.
// 왜 버전을 두나: 받는 항목이 바뀌면 consentVersion 을 올려, 예전 동의로 그냥 로그인되지 않고 다시 묻게 하려고요.
// 저장(이 휴대폰)은 controllers/consent_controller.dart 가 하고, 여기는 화면 없이 테스트할 수 있는 순수 함수만 둡니다.
import 'dart:convert';

/// 저장할 때 쓰는 이름(웹 localStorage 와 같은 이름)
const consentKey = 'jeju-moment:privacy-consent';

/// 처리방침(brand.dart 의 PrivacyText) 시행일. 받는 항목을 바꾸면 함께 올립니다.
const consentVersion = '2026-12-04';

/// 저장된 글 → 지금 버전에 동의했는지. 비었거나 깨졌거나 예전 버전이면 false
bool hasConsent(String? raw) {
  if (raw == null || raw.isEmpty) return false;
  try {
    final value = jsonDecode(raw);
    return value is Map && value['version'] == consentVersion;
  } catch (_) {
    return false;
  }
}

/// 동의한 순간 저장할 글: {"version":"2026-12-04","agreedAt":"2026-12-04T01:23:45.000Z"}
String consentRecord(DateTime now) =>
    jsonEncode({'version': consentVersion, 'agreedAt': now.toUtc().toIso8601String()});
