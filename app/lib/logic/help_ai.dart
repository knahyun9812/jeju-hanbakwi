// 도움말 AI 자유 질문의 계산(순수 함수, 웹 lib/helpAi.ts 와 같은 규칙). 화면 없이 테스트하려고 나눴습니다.
// 서버 부르기는 api/api_client.dart, 상태 · 저장소는 controllers/help_ai_controller.dart 가 합니다.

/// 서버가 받는 질문 길이(docs/api.md: 앞뒤 빈칸을 뺀 1 ~ 200자)
const questionMax = 200;

/// 본인 Gemini 키를 두는 기기 저장소 이름(웹 localStorage 와 같은 이름). 서버에는 저장하지 않습니다.
const geminiKeyStorage = 'jeju-moment:gemini-key';

/// 질문 한 번의 결과: 서버 status 4가지 + 다시 로그인(401) · 서버에 닿지 않음
enum HelpAiOutcome { ok, limit, badKey, unavailable, relogin, offline }

/// 서버 status 글자 → 결과. 모르는 값은 unavailable 로(서버가 새 값을 더해도 앱이 죽지 않게).
HelpAiOutcome outcomeOf(Object? status) => switch (status) {
  'ok' => HelpAiOutcome.ok,
  'limit' => HelpAiOutcome.limit,
  'bad_key' => HelpAiOutcome.badKey,
  _ => HelpAiOutcome.unavailable,
};

/// 시트 아래 칸에 무엇을 보일지
enum HelpAiMode { off, checking, login, key, ask }

enum QuestionProblem { empty, long }

QuestionProblem? questionProblem(String text) {
  final q = text.trim();
  if (q.isEmpty) return QuestionProblem.empty;
  return q.length > questionMax ? QuestionProblem.long : null;
}

/// 보내기를 누를 수 있는지. 보내는 중이면 잠그고(연달아 보내기 막기),
/// 방금 답을 받은 질문과 똑같으면 다시 보내지 않습니다(무료 횟수를 헛되이 쓰지 않게).
bool canSend(String text, {required bool sending, String? lastAnswered}) =>
    !sending && questionProblem(text) == null && text.trim() != lastAnswered;

/// 본인 키를 보낼지: 키가 있고, 무료가 남았다고 확인되지 않았을 때만(무료부터 쓰게).
bool shouldSendOwnKey(String? key, int? freeLeft) => (key?.isNotEmpty ?? false) && (freeLeft == null || freeLeft <= 0);

/// 키 입력칸 → 저장할 값. 빈칸뿐이면 null(저장하지 않음)
String? cleanKey(String text) {
  final key = text.trim();
  return key.isEmpty ? null : key;
}

/// 결과 뒤에 키 입력칸을 열어야 하는지
bool needsKey(HelpAiOutcome outcome) => outcome == HelpAiOutcome.limit || outcome == HelpAiOutcome.badKey;

/// 지금 아래 칸: 설정 없음 → 세션 확인 중 → 로그인 필요 → 키 필요 → 질문 입력.
/// 키 필요: 방금 limit · bad_key 를 받았거나, 무료 0번인데 저장한 키가 없을 때(보내 봐야 limit 이라).
HelpAiMode helpAiMode({
  required bool configured,
  required bool checking,
  required String? token,
  required bool askKey,
  required int? freeLeft,
  required bool hasKey,
}) {
  if (!configured) return HelpAiMode.off;
  if (checking) return HelpAiMode.checking;
  if (token == null) return HelpAiMode.login;
  return askKey || (freeLeft == 0 && !hasKey) ? HelpAiMode.key : HelpAiMode.ask;
}
