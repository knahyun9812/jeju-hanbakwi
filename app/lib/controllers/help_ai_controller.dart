import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/api_client.dart';
import '../logic/help_ai.dart';
import '../logic/help_bot.dart';
import 'login_controller.dart';
import 'safe_notifier.dart';

/// 본인 Gemini 키를 어디에 둘지. 앱은 [PhoneGeminiKeyStorage](이 휴대폰), 테스트는 메모리.
abstract class GeminiKeyStorage {
  Future<String?> load();
  Future<void> save(String? key);
}

/// 이 휴대폰에만 저장(shared_preferences, 웹 localStorage 와 같은 이름). 서버에는 보내 저장하지 않습니다.
class PhoneGeminiKeyStorage implements GeminiKeyStorage {
  @override
  Future<String?> load() async => (await SharedPreferences.getInstance()).getString(geminiKeyStorage);

  @override
  Future<void> save(String? key) async {
    final prefs = await SharedPreferences.getInstance();
    if (key == null) {
      await prefs.remove(geminiKeyStorage);
    } else {
      await prefs.setString(geminiKeyStorage, key);
    }
  }
}

class MemoryGeminiKeyStorage implements GeminiKeyStorage {
  MemoryGeminiKeyStorage([this.key]);
  String? key;

  @override
  Future<String?> load() async => key;

  @override
  Future<void> save(String? next) async => key = next;
}

/// 도움말 AI 자유 질문 상태(웹 hooks/useHelpAi.ts): 남은 무료 횟수 · 본인 키 · 질문 · 보내는 중.
/// 계산은 logic/help_ai.dart. 결과는 [onTurn] 으로 대화 줄(HelpBotController)에 넘깁니다.
/// 서버가 꺼져 있거나 401 이어도 안내 말풍선만 남기고 화면은 그대로 둡니다.
class HelpAiController extends ChangeNotifier with SafeNotifier {
  HelpAiController({required this.api, required this.login, required this.keys, required this.onTurn}) {
    login.addListener(notifyListeners);
    _loadKey();
  }

  final ApiClient api;
  final LoginController login;
  final GeminiKeyStorage keys;
  final ValueChanged<HelpAiTurn> onTurn;

  String question = '';
  int? freeLeft;
  String? ownKey;
  bool askKey = false;
  bool sending = false;
  String? lastAnswered;

  /// 서버가 401 을 준 토큰. 같은 토큰이면 로그인 전처럼 보고 다시 로그인을 안내합니다.
  String? _staleToken;

  String? get token => login.token != null && login.token != _staleToken ? login.token : null;

  HelpAiMode get mode => helpAiMode(
    configured: login.configured,
    // 앱은 Supabase.initialize 가 runApp 전에 저장된 세션을 되살려서 따로 확인할 동안이 없습니다.
    checking: false,
    token: token,
    askKey: askKey,
    freeLeft: freeLeft,
    hasKey: hasKey,
  );

  bool get hasKey => ownKey != null;
  bool get usingOwnKey => shouldSendOwnKey(ownKey, freeLeft);
  bool get sendable => canSend(question, sending: sending, lastAnswered: lastAnswered);

  Future<void> _loadKey() async {
    try {
      ownKey = await keys.load();
    } catch (_) {
      ownKey = null; // 저장소를 못 읽으면 키 없이
    }
    notifyListeners();
  }

  void setQuestion(String text) {
    question = text;
    notifyListeners();
  }

  /// 시트를 열 때: 로그인돼 있으면 남은 무료 횟수. 실패하면 숫자만 안 보입니다(401 이면 로그인 칸으로).
  Future<void> refreshUsage() async {
    final t = token;
    if (t == null) return;
    try {
      freeLeft = await api.getHelpUsage(token: t);
    } on ApiException catch (e) {
      if (e.isUnauthorized) _staleToken = t;
    }
    notifyListeners();
  }

  Future<void> send() async {
    final t = token;
    if (t == null || !sendable) return;
    final q = question.trim();
    // 다시 그리기 전에 두 번 눌러도 한 번만 보내게, await 전에 바로 잠급니다.
    sending = true;
    notifyListeners();
    try {
      final result = await api.askHelp(q, token: t, ownKey: usingOwnKey ? ownKey : null);
      freeLeft = result.freeLeft;
      onTurn(HelpAiTurn(q, result.outcome, result.answer));
      // 키가 이미 있는데 limit 이면(남은 횟수를 잘못 알았던 것) 다음엔 키를 보내므로 입력칸을 열지 않습니다.
      askKey = needsKey(result.outcome) && !(result.outcome == HelpAiOutcome.limit && hasKey);
      if (result.outcome == HelpAiOutcome.ok) {
        lastAnswered = q;
        question = '';
      }
    } on ApiException catch (e) {
      if (e.isUnauthorized) _staleToken = t;
      onTurn(HelpAiTurn(q, e.isUnauthorized ? HelpAiOutcome.relogin : HelpAiOutcome.offline));
    } catch (_) {
      // 응답 모양이 이상해도 화면은 죽지 않게
      onTurn(HelpAiTurn(q, HelpAiOutcome.unavailable));
    } finally {
      sending = false;
      notifyListeners();
    }
  }

  Future<void> saveKey(String text) async {
    final key = cleanKey(text);
    if (key == null) return;
    ownKey = key;
    askKey = false;
    notifyListeners();
    try {
      await keys.save(key);
    } catch (_) {
      // 저장소를 못 써도 이번 실행 동안은 기억합니다.
    }
  }

  Future<void> clearKey() async {
    ownKey = null;
    notifyListeners();
    try {
      await keys.save(null);
    } catch (_) {}
  }

  Future<void> signIn() => login.signIn();
  Future<void> signOut() => login.signOut();

  @override
  void dispose() {
    login.removeListener(notifyListeners);
    super.dispose();
  }
}
