// 구글 로그인 전에 띄우는 「개인정보 수집 · 이용 동의」 칸(웹 components/ConsentDialog.tsx).
// 필수 체크를 해야 「동의하고 구글로 로그인」이 눌립니다. 처리방침 전문은 시트 위에 화면으로 열어, 돌아오면 대화가 그대로입니다.
import 'package:flutter/material.dart';

import '../brand.dart';
import '../screens/privacy_screen.dart';
import '../theme.dart';
import 'open_link.dart';

class ConsentBox extends StatefulWidget {
  const ConsentBox({super.key, required this.onAgree, required this.onCancel});
  final VoidCallback onAgree;
  final VoidCallback onCancel;

  @override
  State<ConsentBox> createState() => _ConsentBoxState();
}

class _ConsentBoxState extends State<ConsentBox> {
  bool _checked = false;

  @override
  Widget build(BuildContext context) {
    const small = TextStyle(fontSize: 12);
    // 체크 줄(ListTile)의 눌림 효과가 보이도록 배경을 Container 가 아니라 Material 로 칠합니다.
    return Material(
      color: AppColors.skyTop,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppColors.line),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(PrivacyText.consentTitle, style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            for (final (k, v) in PrivacyText.consentRows)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 64,
                      child: Text(
                        k,
                        style: small.copyWith(fontWeight: FontWeight.bold, color: AppColors.muted),
                      ),
                    ),
                    Expanded(child: Text(v, style: small)),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            Text(PrivacyText.consentRefuse, style: small.copyWith(color: AppColors.muted)),
            CheckboxListTile(
              value: _checked,
              onChanged: (v) => setState(() => _checked = v ?? false),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: const Text(PrivacyText.consentCheck, style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: LinkText('${PrivacyText.consentPolicyLink} →', onTap: () => PrivacyScreen.open(context)),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(onPressed: widget.onCancel, child: const Text(PrivacyText.consentCancel)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: _checked ? widget.onAgree : null,
                    child: const Text(PrivacyText.consentAgree),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
