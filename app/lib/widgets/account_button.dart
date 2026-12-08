// 홈 표지 로고 오른쪽 로그인 · 로그아웃 단추(웹 components/AccountButton.tsx).
// 도움말 안에만 있던 로그인을 홈에서 바로 할 수 있게 합니다. 로그인 상태는 AppScope 의 LoginController 하나를 같이 써서,
// 여기서 로그인하면 도움말 AI · 후기에도 바로 반영됩니다.
// 로그인 전에는 도움말과 같은 개인정보 동의 칸(ConsentBox)을 아래 시트로 띄우고, 한 번 동의했으면 바로 구글로 갑니다.
// Supabase 설정 값이 없으면(로그인 꺼짐) 아무것도 그리지 않습니다.
import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../logic/account.dart';
import '../theme.dart';
import 'consent_box.dart';

class AccountButton extends StatelessWidget {
  const AccountButton({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final login = scope.login;
    return ListenableBuilder(
      listenable: login,
      builder: (context, _) {
        if (!login.configured) return const SizedBox.shrink();
        if (login.token != null) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AccountText.hello(maskedName(login.email)),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.muted),
              ),
              const SizedBox(width: 6),
              OutlinedButton.icon(
                onPressed: login.signOut,
                icon: const Icon(Icons.logout, size: 16),
                label: const Text(AccountText.logout),
                style: _pill,
              ),
            ],
          );
        }
        return FilledButton.icon(
          onPressed: () => scope.consent.agreed ? login.signIn() : _askConsent(context),
          icon: const Icon(Icons.login, size: 16),
          label: const Text(AccountText.login),
          style: _pill,
        );
      },
    );
  }

  /// 동의 칸을 아래 시트로: 보던 홈 화면을 밀어내지 않고, 취소하면 그대로 돌아옵니다.
  void _askConsent(BuildContext context) {
    final scope = AppScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: ConsentBox(
            onCancel: () => Navigator.pop(sheet),
            onAgree: () async {
              await scope.consent.agree();
              if (sheet.mounted) Navigator.pop(sheet);
              await scope.login.signIn();
            },
          ),
        ),
      ),
    );
  }
}

// 작은 알약 모양(웹의 rounded-pill 단추와 같은 느낌)
final _pill = ButtonStyle(
  visualDensity: VisualDensity.compact,
  padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12)),
  textStyle: const WidgetStatePropertyAll(TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
  shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.pill))),
);
