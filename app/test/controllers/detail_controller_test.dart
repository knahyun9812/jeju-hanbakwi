import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/controllers/detail_controller.dart';
import 'package:jeju_hanbakwi/models/festival.dart';

import '../support.dart';

void main() {
  final show = make('show', [12], kind: FestivalKind.exhibition, dates: const DateRange('2026-12-01', '2026-12-20'));

  test('상세와 AI 꿀팁을 따로 받아 둘 다 ready', () async {
    final c = DetailController(api: FakeApi(festivals: [show]), id: 'show');
    await c.load();
    expect(c.status, DetailStatus.ready);
    expect(c.detail!.info.first.label, '기간');
    expect(c.aiStatus, AiStatus.ready);
    expect(c.ai!.tips, ['일찍 가면 한적해요.']);
  });

  test('없는 행사는 notFound, 서버가 꺼져 있으면 error', () async {
    final c = DetailController(api: FakeApi(festivals: [show]), id: 'nope');
    await c.load();
    expect(c.status, DetailStatus.notFound);

    final down = DetailController(api: FakeApi(festivals: [show])..failDetail = true, id: 'show');
    await down.load();
    expect(down.status, DetailStatus.error);
  });

  test('AI 꿀팁이 실패해도 상세는 그대로', () async {
    final c = DetailController(api: FakeApi(festivals: [show])..failAi = true, id: 'show');
    await c.load();
    expect(c.status, DetailStatus.ready);
    expect(c.aiStatus, AiStatus.error);
  });
}
