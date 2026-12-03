// 도움말 챗봇의 대화 줄을 만드는 순수 함수(웹 lib/helpBot.ts 와 같은 규칙). 화면 없이 테스트하려고 나눴습니다.
// 사용자가 고른 것(picks)만 저장하고, 말풍선 목록과 아래 선택지는 매번 여기서 계산합니다.
import '../brand.dart';

/// 대화에 쌓이는 것 하나(목차 고르기 · 2단계의 AI 질문)
sealed class HelpEntry {
  const HelpEntry();
}

/// 사용자가 누른 것 하나: 목차(topic) · 그 안의 질문(question 번호) · 처음 목차로(topic = null)
class HelpPick extends HelpEntry {
  const HelpPick(this.topic, [this.question]);
  final String? topic;
  final int? question;
}

class HelpMessage {
  const HelpMessage.me(this.text) : fromMe = true, status = null, link = null;
  const HelpMessage.bot(this.text, {this.status, this.link}) : fromMe = false;
  final bool fromMe;
  final String text;
  final HelpStatus? status;
  final HelpLink? link;
}

/// 아래 선택지 버튼 하나
class HelpChoice {
  const HelpChoice(this.label, this.pick);
  final String label;
  final HelpPick pick;
}

HelpTopic? findTopic(String? id, [List<HelpTopic> topics = HelpText.topics]) {
  for (final t in topics) {
    if (t.id == id) return t;
  }
  return null;
}

/// 고른 순서대로 말풍선을 쌓습니다. 맨 처음은 언제나 인사말. 없는 번호는 건너뜁니다(낡은 값이 와도 화면이 죽지 않게).
List<HelpMessage> helpThread(List<HelpEntry> picks, [List<HelpTopic> topics = HelpText.topics]) {
  final thread = <HelpMessage>[const HelpMessage.bot(HelpText.greeting)];
  for (final entry in picks) {
    switch (entry) {
      case HelpPick(topic: null):
        thread.addAll(const [HelpMessage.me(HelpText.backToTopics), HelpMessage.bot(HelpText.again)]);
      case HelpPick(:final topic, :final question):
        final t = findTopic(topic, topics);
        if (t == null) continue;
        if (question == null) {
          thread.addAll([HelpMessage.me(t.title), HelpMessage.bot(t.summary, link: t.link)]);
          continue;
        }
        if (question < 0 || question >= t.questions.length) continue;
        final item = t.questions[question];
        thread.addAll([HelpMessage.me(item.q), HelpMessage.bot(item.a, status: item.status)]);
    }
  }
  return thread;
}

/// 지금 보고 있는 목차: 마지막으로 고른 것의 topic(처음 목차로를 눌렀으면 null). AI 질문은 목차를 바꾸지 않습니다.
String? currentTopic(List<HelpEntry> picks) {
  for (final entry in picks.reversed) {
    if (entry is HelpPick) return entry.topic;
  }
  return null;
}

/// 아래 선택지: 목차 밖이면 다섯 목차, 목차 안이면 그 질문들 + 처음 목차로
List<HelpChoice> helpChoices(List<HelpEntry> picks, [List<HelpTopic> topics = HelpText.topics]) {
  final topic = findTopic(currentTopic(picks), topics);
  if (topic == null) return [for (final t in topics) HelpChoice(t.title, HelpPick(t.id))];
  return [
    for (var i = 0; i < topic.questions.length; i++) HelpChoice(topic.questions[i].q, HelpPick(topic.id, i)),
    const HelpChoice(HelpText.backToTopics, HelpPick(null)),
  ];
}
