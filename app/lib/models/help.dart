import '../logic/help_ai.dart';

/// POST /help/ask 의 응답(docs/api.md). status 글자는 [HelpAiOutcome] 으로 바꿔 둡니다.
class HelpAskResult {
  const HelpAskResult({required this.answer, required this.outcome, required this.freeLeft});

  final String answer;
  final HelpAiOutcome outcome;

  /// 이 요청 뒤 오늘 남은 무료 횟수(0 ~ 3). 서버가 안 주면 null(모름)
  final int? freeLeft;

  factory HelpAskResult.fromJson(Map<String, dynamic> json) => HelpAskResult(
    answer: json['answer'] is String ? json['answer'] as String : '',
    outcome: outcomeOf(json['status']),
    freeLeft: (json['free_left'] as num?)?.toInt(),
  );
}
