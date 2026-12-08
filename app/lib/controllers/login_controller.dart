import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';
import 'safe_notifier.dart';

/// 구글 로그인 창구. 앱은 [SupabaseLoginGate], 테스트는 가짜를 꽂습니다.
/// (AGENTS.md: 화면은 Supabase 를 구글 로그인에만 씁니다. 데이터는 서버 주소로만)
abstract class LoginGate {
  /// Supabase 주소 · 공개 키가 env.json 에 있는지
  bool get configured;

  /// 지금 토큰(로그인 전이면 null)과, 로그인 · 로그아웃 · 토큰 갱신마다 바뀐 토큰
  String? get token;
  Stream<String?> get tokenChanges;

  /// 로그인한 구글 이메일(로그인 전이면 null). 화면에는 앞 두 글자만 보입니다(logic/account.dart).
  String? get email;

  Future<void> signIn();
  Future<void> signOut();
}

/// 브라우저로 구글 로그인 → `com.goldmagnet.jejuhanbakwi://login-callback` 으로 돌아오며 토큰을 받습니다.
/// 주소 맨 앞(scheme)에는 밑줄을 쓸 수 없어(Supabase 가 거절), 패키지 이름의 jeju_hanbakwi 에서 밑줄을 뺐습니다.
/// 이 주소는 Supabase 의 Redirect URLs 와 AndroidManifest.xml 에 같이 등록돼 있어야 합니다.
class SupabaseLoginGate implements LoginGate {
  static const redirect = 'com.goldmagnet.jejuhanbakwi://login-callback';

  /// main 에서 한 번. 설정 값이 없으면 아무것도 안 하고 로그인만 꺼집니다.
  static Future<void> init() async {
    if (!Config.supabaseConfigured) return;
    await Supabase.initialize(url: Config.supabaseUrl, publishableKey: Config.supabaseAnonKey);
  }

  @override
  bool get configured => Config.supabaseConfigured;

  GoTrueClient get _auth => Supabase.instance.client.auth;

  @override
  String? get token => configured ? _auth.currentSession?.accessToken : null;

  @override
  Stream<String?> get tokenChanges =>
      configured ? _auth.onAuthStateChange.map((s) => s.session?.accessToken) : const Stream.empty();

  @override
  String? get email => configured ? _auth.currentUser?.email : null;

  @override
  Future<void> signIn() async {
    if (!configured) return;
    await _auth.signInWithOAuth(OAuthProvider.google, redirectTo: redirect);
  }

  @override
  Future<void> signOut() async {
    if (!configured) return;
    try {
      await _auth.signOut();
    } catch (_) {
      // Supabase 에 닿지 못해도 이 기기의 로그인 정보는 지워, 로그아웃이 안 되는 일이 없게 합니다.
      await _auth.signOut(scope: SignOutScope.local);
    }
  }
}

/// 로그인 상태(웹 hooks/useLogin.ts). 도움말 AI 칸이 듣습니다.
class LoginController extends ChangeNotifier with SafeNotifier {
  LoginController(this.gate) : token = gate.token {
    _sub = gate.tokenChanges.listen((next) {
      token = next;
      notifyListeners();
    });
  }

  final LoginGate gate;
  String? token;
  StreamSubscription<String?>? _sub;

  bool get configured => gate.configured;
  String? get email => token == null ? null : gate.email;

  Future<void> signIn() => gate.signIn();
  Future<void> signOut() => gate.signOut();

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
