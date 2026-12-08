import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/logic/account.dart';

void main() {
  test('이메일 앞 두 글자 + ** 만 보인다(서버 후기 작성자 이름 · 웹과 같음)', () {
    expect(maskedName('jejulover@gmail.com'), 'je**');
  });

  test('앞부분이 한 글자면 그 한 글자만', () {
    expect(maskedName('a@b.com'), 'a**');
  });

  test('이메일이 없으면 익명', () {
    expect(maskedName(null), '익명**');
    expect(maskedName(''), '익명**');
  });
}
