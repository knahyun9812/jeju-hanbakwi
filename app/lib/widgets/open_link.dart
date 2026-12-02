import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// 공식 안내 · 정보 사이트 · 지도 주소를 바깥 브라우저로 엽니다.
/// 열지 못하면(브라우저 없음 등) 앱이 죽지 않고 아래쪽에 안내를 띄웁니다.
Future<void> openLink(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final uri = Uri.tryParse(url);
  var opened = false;
  if (uri != null) {
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      opened = false;
    }
  }
  if (!opened) messenger?.showSnackBar(const SnackBar(content: Text('링크를 열지 못했어요.')));
}

/// 밑줄 그은 링크 글자(웹의 <a className="underline">)
class LinkText extends StatelessWidget {
  const LinkText(this.text, {super.key, required this.onTap, this.style});
  final String text;
  final VoidCallback onTap;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(text, style: (style ?? const TextStyle()).copyWith(decoration: TextDecoration.underline)),
      ),
    );
  }
}
