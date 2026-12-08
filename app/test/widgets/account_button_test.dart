// 홈 표지 로그인 · 로그아웃 단추: 꺼짐이면 안 보임 / 로그인 전 → 동의 시트 → 구글 / 로그인 뒤 → 이름 · 로그아웃
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/controllers/consent_controller.dart';
import 'package:jeju_hanbakwi/logic/consent.dart';

import '../controllers/help_ai_controller_test.dart' show FakeLoginGate;
import '../support.dart';
import '../screens/festivals_screen_test.dart' show openHome;

void main() {
  testWidgets('로그인 설정이 없으면 단추가 없다', (tester) async {
    await openHome(tester, FakeApi());
    expect(find.text(AccountText.login), findsNothing);
    expect(find.text(AccountText.logout), findsNothing);
  });

  testWidgets('동의 전: 로그인 → 동의 시트 → 동의하면 구글로', (tester) async {
    final gate = FakeLoginGate(email: 'jejulover@gmail.com');
    final consent = MemoryConsentStorage();
    await openHome(tester, FakeApi(), login: gate, consent: consent);

    await tester.tap(find.text(AccountText.login));
    await tester.pumpAndSettle();
    expect(find.text(PrivacyText.consentTitle), findsOneWidget);
    expect(gate.signInCalls, 0);

    await tester.tap(find.text(PrivacyText.consentCheck));
    await tester.pumpAndSettle();
    await tester.tap(find.text(PrivacyText.consentAgree));
    await tester.pumpAndSettle();
    expect(gate.signInCalls, 1);
    expect(hasConsent(consent.record), isTrue);
    expect(find.text(PrivacyText.consentTitle), findsNothing);

    // 로그인되면 가린 이름 + 로그아웃
    expect(find.text(AccountText.hello('je**')), findsOneWidget);
    await tester.tap(find.text(AccountText.logout));
    await tester.pumpAndSettle();
    expect(find.text(AccountText.login), findsOneWidget);
  });

  testWidgets('이미 동의했으면 동의 칸 없이 바로 구글로', (tester) async {
    final gate = FakeLoginGate();
    await openHome(tester, FakeApi(), login: gate, consent: MemoryConsentStorage(consentRecord(DateTime(2026, 12, 4))));
    await tester.tap(find.text(AccountText.login));
    await tester.pumpAndSettle();
    expect(find.text(PrivacyText.consentTitle), findsNothing);
    expect(gate.signInCalls, 1);
  });
}
