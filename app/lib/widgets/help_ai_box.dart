// 도움말 시트 아래 「AI 자유 질문」 칸(웹 components/HelpAiBox.tsx). 상태는 HelpAiController 가 갖고, 여기는 그리기만 합니다.
// mode: off(로그인 설정 없음) · checking · login · key(본인 Gemini 키 입력) · ask(질문 입력)
import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../controllers/help_ai_controller.dart';
import '../logic/help_ai.dart';
import '../theme.dart';
import 'consent_box.dart';
import 'open_link.dart';

const _small = TextStyle(fontSize: 12, color: AppColors.muted);

class HelpAiBox extends StatelessWidget {
  const HelpAiBox({super.key, required this.ai});
  final HelpAiController ai;

  @override
  Widget build(BuildContext context) => switch (ai.mode) {
    HelpAiMode.off => const Text(HelpText.aiLoginOff, style: _small),
    HelpAiMode.checking => const Text(HelpText.aiChecking, style: _small),
    HelpAiMode.login => _LoginButton(ai: ai),
    HelpAiMode.key => _KeyForm(ai: ai),
    HelpAiMode.ask => _AskForm(ai: ai),
  };
}

/// 로그인 버튼. 개인정보 수집 · 이용에 아직 동의하지 않았으면 동의 칸부터 보여 줍니다.
class _LoginButton extends StatefulWidget {
  const _LoginButton({required this.ai});
  final HelpAiController ai;

  @override
  State<_LoginButton> createState() => _LoginButtonState();
}

class _LoginButtonState extends State<_LoginButton> {
  bool _asking = false;

  @override
  Widget build(BuildContext context) {
    final consent = AppScope.of(context).consent;
    if (_asking) {
      return ConsentBox(
        onCancel: () => setState(() => _asking = false),
        onAgree: () async {
          await consent.agree();
          widget.ai.signIn();
        },
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: () => consent.agreed ? widget.ai.signIn() : setState(() => _asking = true),
          icon: const Icon(Icons.login, size: 18),
          label: const Text(HelpText.aiLogin),
        ),
        const SizedBox(height: 6),
        const Text(HelpText.aiLoginWhy, style: _small),
      ],
    );
  }
}

/// 질문 입력칸 + 보내기. 입력 글은 컨트롤러가 들고 있어, 답을 받으면(ok) 칸이 비워집니다.
class _AskForm extends StatefulWidget {
  const _AskForm({required this.ai});
  final HelpAiController ai;

  @override
  State<_AskForm> createState() => _AskFormState();
}

class _AskFormState extends State<_AskForm> {
  late final _text = TextEditingController(text: widget.ai.question);

  @override
  void initState() {
    super.initState();
    widget.ai.addListener(_sync);
  }

  /// ok 로 질문이 비워졌으면 입력칸도 비웁니다(그리는 중이 아니라 알림을 받을 때 바꿔야 안전).
  void _sync() {
    if (widget.ai.question != _text.text) _text.text = widget.ai.question;
  }

  @override
  void dispose() {
    widget.ai.removeListener(_sync);
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ai = widget.ai;
    final tooLong = questionProblem(ai.question) == QuestionProblem.long;
    final status = tooLong
        ? HelpText.aiTooLong
        : ai.usingOwnKey && ai.hasKey
        ? HelpText.aiOwnKeyInUse
        : ai.freeLeft != null
        ? HelpText.aiFreeLeft(ai.freeLeft!)
        : '${ai.question.trim().length}/$questionMax';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _text,
                // 보내는 중엔 읽기만(disabled 면 포커스가 빠져 답을 받은 뒤 바로 이어 쓰기 어려움)
                readOnly: ai.sending,
                onChanged: ai.setQuestion,
                onSubmitted: (_) => ai.send(),
                textInputAction: TextInputAction.send,
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(
                  hintText: HelpText.aiPlaceholder,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: HelpText.aiSend,
              onPressed: ai.sendable ? ai.send : null,
              style: IconButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              icon: const Icon(Icons.send, size: 20),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: Text(
                status,
                style: tooLong ? _small.copyWith(color: AppColors.primaryDark, fontWeight: FontWeight.bold) : _small,
              ),
            ),
            if (ai.hasKey) _SmallLink(HelpText.aiKeyClear, onTap: ai.clearKey),
            _SmallLink(HelpText.aiLogout, onTap: ai.signOut),
          ],
        ),
      ],
    );
  }
}

/// 본인 Gemini 키 넣기(무료를 다 썼거나 키가 틀렸을 때)
class _KeyForm extends StatefulWidget {
  const _KeyForm({required this.ai});
  final HelpAiController ai;

  @override
  State<_KeyForm> createState() => _KeyFormState();
}

class _KeyFormState extends State<_KeyForm> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _save() {
    widget.ai.saveKey(_text.text);
    _text.clear();
  }

  @override
  Widget build(BuildContext context) {
    final ai = widget.ai;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: AppColors.sky, borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(HelpText.aiKeyTitle, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              ),
              if (ai.freeLeft != null) Text(HelpText.aiFreeLeft(ai.freeLeft!), style: _small),
            ],
          ),
          const SizedBox(height: 4),
          const Text(HelpText.aiKeyHow, style: TextStyle(fontSize: 12)),
          Align(
            alignment: Alignment.centerLeft,
            child: LinkText('${HelpText.aiKeyGet} →', onTap: () => openLink(context, HelpText.aiKeyGetUrl)),
          ),
          const SizedBox(height: 6),
          ListenableBuilder(
            listenable: _text,
            builder: (context, _) => Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _text,
                    obscureText: true,
                    autocorrect: false,
                    enableSuggestions: false,
                    onSubmitted: (_) => _save(),
                    style: const TextStyle(fontSize: 14),
                    decoration: const InputDecoration(
                      hintText: HelpText.aiKeyPlaceholder,
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _text.text.trim().isEmpty ? null : _save,
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
                  child: const Text(HelpText.aiKeySave),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Expanded(child: Text(HelpText.aiKeyNote, style: _small)),
              if (ai.hasKey) _SmallLink(HelpText.aiKeyClear, onTap: ai.clearKey),
            ],
          ),
        ],
      ),
    );
  }
}

class _SmallLink extends StatelessWidget {
  const _SmallLink(this.label, {required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(
      foregroundColor: AppColors.muted,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      minimumSize: const Size(0, 32),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: Text(label, style: const TextStyle(fontSize: 12, decoration: TextDecoration.underline)),
  );
}
