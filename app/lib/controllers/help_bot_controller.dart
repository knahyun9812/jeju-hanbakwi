import 'package:flutter/foundation.dart';

import '../logic/help_bot.dart';

/// 도움말 챗봇 상태(웹 hooks/useHelpBot.ts). 고른 것만 쌓고, 말풍선 · 선택지는 logic/help_bot.dart 가 계산합니다.
/// 시트를 닫았다 열어도 대화가 남도록 탭 틀(HomeShell)이 하나를 들고 있습니다.
class HelpBotController extends ChangeNotifier {
  final List<HelpEntry> _picks = [];

  List<HelpMessage> get thread => helpThread(_picks);
  List<HelpChoice> get choices => helpChoices(_picks);

  /// 목차 고르기(HelpPick) · AI 질문 결과(HelpAiTurn) 모두 여기로 쌓습니다.
  void choose(HelpEntry pick) {
    _picks.add(pick);
    notifyListeners();
  }
}
