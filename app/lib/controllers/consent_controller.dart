import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../logic/consent.dart';

/// 동의 기록을 어디에 둘지. 앱은 [PhoneConsentStorage](이 휴대폰), 테스트는 메모리에 둡니다.
abstract class ConsentStorage {
  Future<String?> load();
  Future<void> save(String record);
}

/// 이 휴대폰에 저장(shared_preferences). 웹과 같은 JSON 글 하나로 둡니다.
class PhoneConsentStorage implements ConsentStorage {
  @override
  Future<String?> load() async => (await SharedPreferences.getInstance()).getString(consentKey);

  @override
  Future<void> save(String record) async => (await SharedPreferences.getInstance()).setString(consentKey, record);
}

class MemoryConsentStorage implements ConsentStorage {
  MemoryConsentStorage([this.record]);
  String? record;

  @override
  Future<String?> load() async => record;

  @override
  Future<void> save(String record) async => this.record = record;
}

/// 개인정보 수집 · 이용 동의 상태(웹 hooks/useConsent.ts). 도움말 AI 의 로그인 버튼이 씁니다.
class ConsentController extends ChangeNotifier {
  ConsentController({required this.storage});

  final ConsentStorage storage;
  bool agreed = false;

  /// 저장된 기록을 읽습니다. 못 읽으면 "동의 안 함"으로 두어 로그인 전에 다시 묻습니다.
  Future<void> load() async {
    try {
      agreed = hasConsent(await storage.load());
    } catch (_) {
      agreed = false;
    }
    notifyListeners();
  }

  /// 동의: 화면은 바로 바꾸고, 저장에 실패해도 이번 실행 동안은 기억합니다.
  Future<void> agree() async {
    agreed = true;
    notifyListeners();
    try {
      await storage.save(consentRecord(DateTime.now()));
    } catch (_) {}
  }
}
