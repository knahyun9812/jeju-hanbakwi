import 'package:flutter/material.dart';

import '../brand.dart';
import '../theme.dart';

/// 개인정보 처리방침(웹 /privacy). 글은 brand.dart 의 PrivacyText 한 곳에 있습니다.
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PrivacyScreen()));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(PrivacyText.title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(PrivacyText.effective, style: TextStyle(fontSize: 13, color: AppColors.muted)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.skyTop, borderRadius: BorderRadius.circular(AppRadius.card)),
            child: const Text(PrivacyText.draftNote, style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 12),
          const Text(PrivacyText.intro),
          for (final s in PrivacyText.sections) ...[
            const SizedBox(height: 16),
            Text(s.h, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            for (final item in s.items)
              Padding(padding: const EdgeInsets.only(left: 8, top: 2), child: Text('· $item')),
          ],
        ],
      ),
    );
  }
}
