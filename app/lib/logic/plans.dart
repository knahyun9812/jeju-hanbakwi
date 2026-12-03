// 갈 날 계산. 웹 web/src/lib/plans.ts 와 같은 규칙 · 같은 저장 모양({"id": "2026-12-20"} JSON)입니다.
// 가고 싶은 곳마다 "언제 갈지" 날짜 하나를 두어 내 캘린더에 찍습니다.
// 저장(이 휴대폰)은 controllers/plans_controller.dart 가 하고, 여기는 화면 없이 테스트할 수 있는 순수 함수만 둡니다.
import 'dart:convert';

/// 저장할 때 쓰는 이름(웹 localStorage 와 같은 이름)
const plansKey = 'jeju-moment:plans';

final _day = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// 저장된 글 → 갈 날 표(id → "2026-12-20"). 비었거나 깨진 값, 날짜가 이상한 칸은 버립니다(화면이 죽지 않게).
Map<String, String> parsePlans(String? raw) {
  if (raw == null || raw.isEmpty) return {};
  try {
    final value = jsonDecode(raw);
    if (value is! Map) return {};
    return {
      for (final MapEntry(:key, :value) in value.entries)
        if (key is String && value is String && _day.hasMatch(value)) key: value,
    };
  } catch (_) {
    return {};
  }
}

/// 갈 날 표 → 저장할 글
String encodePlans(Map<String, String> plans) => jsonEncode(plans);

/// 갈 날을 정합니다(이미 있으면 바꿈). 원래 표는 그대로 둡니다.
Map<String, String> setPlan(Map<String, String> plans, String id, String date) => {...plans, id: date};

/// 갈 날을 지웁니다.
Map<String, String> clearPlan(Map<String, String> plans, String id) => {...plans}..remove(id);
