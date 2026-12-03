// 도움말 챗봇(웹 components/HelpBot.tsx): 탭 오른쪽 아래 떠 있는 버튼 → 누르면 아래에서 올라오는 대화 시트.
// 정해 둔 답(brand.dart 의 HelpText)을 말풍선으로 보여 주고, 바로 가기를 누르면 시트를 닫고 그 탭으로 갑니다.
import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../controllers/help_bot_controller.dart';
import '../logic/help_bot.dart';
import '../theme.dart';

/// 오른쪽 아래 둥근 버튼. Scaffold 의 floatingActionButton 자리에 둡니다.
class HelpBotButton extends StatelessWidget {
  const HelpBotButton({super.key, required this.controller});
  final HelpBotController controller;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      tooltip: HelpText.open,
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      shape: const CircleBorder(),
      onPressed: () => openHelpSheet(context, controller),
      child: const Icon(Icons.support_agent, size: 28),
    );
  }
}

Future<void> openHelpSheet(BuildContext context, HelpBotController controller) {
  final shell = AppScope.of(context).shell;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.card))),
    // 화면의 80% 까지만(웹 max-h-[80vh])
    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
    builder: (sheetContext) => HelpSheet(
      controller: controller,
      onGo: (tab) {
        Navigator.of(sheetContext).pop();
        shell.goTab(tab);
      },
    ),
  );
}

/// 시트 안: 제목줄 · 말풍선 목록 · 아래 선택지
class HelpSheet extends StatefulWidget {
  const HelpSheet({super.key, required this.controller, required this.onGo});
  final HelpBotController controller;
  final ValueChanged<int> onGo;

  @override
  State<HelpSheet> createState() => _HelpSheetState();
}

class _HelpSheetState extends State<HelpSheet> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_toBottom);
    _toBottom();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_toBottom);
    _scroll.dispose();
    super.dispose();
  }

  /// 새 말풍선이 생기면 맨 아래로(대화창처럼). 그린 뒤에야 길이를 알 수 있어 한 프레임 뒤에 움직입니다.
  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    });
  }

  @override
  Widget build(BuildContext context) {
    final bot = widget.controller;
    return ListenableBuilder(
      listenable: bot,
      builder: (context, _) => Column(
        mainAxisSize: MainAxisSize.min,
        // 선택지 줄이 가운데로 몰리지 않고 말풍선처럼 왼쪽에서 시작하게
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
            child: Row(
              children: [
                const Icon(Icons.support_agent, color: AppColors.primary, size: 20),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(HelpText.title, style: TextStyle(fontWeight: FontWeight.bold)),
                ),
                IconButton(
                  tooltip: HelpText.close,
                  icon: const Icon(Icons.close, color: AppColors.muted),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.line),
          Flexible(
            child: ListView(
              controller: _scroll,
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              children: [for (final m in bot.thread) _Bubble(m, onGo: widget.onGo)],
            ),
          ),
          const Divider(height: 1, color: AppColors.line),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final c in bot.choices)
                  ActionChip(
                    label: Text(c.label, style: const TextStyle(fontFamily: 'Pretendard', fontSize: 13)),
                    side: BorderSide(
                      color: c.pick.topic == null ? AppColors.line : AppColors.primary.withValues(alpha: 0.4),
                    ),
                    onPressed: () => bot.choose(c.pick),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 말풍선 하나: 내 것은 오른쪽 감귤색, 봇은 왼쪽 하늘색(+ 상태 배지 · 바로 가기)
class _Bubble extends StatelessWidget {
  const _Bubble(this.message, {required this.onGo});
  final HelpMessage message;
  final ValueChanged<int> onGo;

  @override
  Widget build(BuildContext context) {
    final m = message;
    final link = m.link;
    final status = m.status;
    return Align(
      alignment: m.fromMe ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.8),
        decoration: BoxDecoration(
          color: m.fromMe ? AppColors.primary : AppColors.sky,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (status != null) ...[HelpStatusBadge(status), const SizedBox(height: 6)],
            Text(m.text, style: TextStyle(fontSize: 14, color: m.fromMe ? Colors.white : AppColors.ink)),
            if (link != null)
              TextButton(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.only(top: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: AppColors.secondary,
                ),
                onPressed: () => onGo(link.tab),
                child: Text(
                  '${link.label} ${HelpText.go} →',
                  style: const TextStyle(fontWeight: FontWeight.bold, decoration: TextDecoration.underline),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 답 옆 상태 배지: 있는 기능 · 일부 · 준비 중을 색으로도 구분(웹 STATUS_CLASS)
class HelpStatusBadge extends StatelessWidget {
  const HelpStatusBadge(this.status, {super.key});
  final HelpStatus status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      HelpStatus.ready => (AppColors.secondary.withValues(alpha: 0.1), AppColors.secondary),
      HelpStatus.partial => (AppColors.primary.withValues(alpha: 0.1), AppColors.primaryDark),
      HelpStatus.soon => (AppColors.line, AppColors.muted),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Text(
        HelpText.status(status),
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: fg),
      ),
    );
  }
}
