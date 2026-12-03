import 'package:flutter/material.dart';

import '../brand.dart';
import '../logic/when.dart' show shortDay;
import '../theme.dart';

/// 나만의 리스트 카드 아래 한 줄(웹 components/VisitBar.tsx 와 같음).
/// 가고 싶은 곳이면 날짜를 골라 「다녀왔어요」, 다녀온 곳이면 다녀온 날 + 「되돌리기」.
/// 날짜는 기본이 오늘이고, 앞으로의 날은 고를 수 없게 합니다(다녀온 날이므로).
class VisitBar extends StatefulWidget {
  const VisitBar({
    super.key,
    required this.name,
    required this.today,
    required this.onVisit,
    required this.onUndo,
    this.visitedOn,
  });

  final String name;
  final String today;

  /// 다녀온 날. 없으면 아직 가고 싶은 곳
  final String? visitedOn;
  final ValueChanged<String> onVisit;
  final VoidCallback onUndo;

  @override
  State<VisitBar> createState() => _VisitBarState();
}

class _VisitBarState extends State<VisitBar> {
  String? _picked;

  String get _date => _picked ?? widget.today;

  Future<void> _pick() async {
    final today = DateTime.parse(widget.today);
    final chosen = await showDatePicker(
      context: context,
      initialDate: DateTime.parse(_date),
      firstDate: DateTime(today.year - 5),
      lastDate: today,
      helpText: MyListText.visitDate,
    );
    if (chosen == null) return;
    setState(() => _picked = chosen.toIso8601String().substring(0, 10));
  }

  @override
  Widget build(BuildContext context) {
    final visitedOn = widget.visitedOn;
    final Widget row;
    if (visitedOn != null) {
      row = Row(
        children: [
          Expanded(
            child: Text(MyListText.visitedOn(shortDay(visitedOn)), style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
          OutlinedButton.icon(
            onPressed: widget.onUndo,
            icon: const Icon(Icons.undo, size: 16),
            label: Text(MyListText.undo, semanticsLabel: '${widget.name} ${MyListText.undo}'),
          ),
        ],
      );
    } else {
      row = Row(
        children: [
          const Text(MyListText.visitDate, style: TextStyle(fontSize: 12, color: AppColors.muted)),
          const SizedBox(width: 8),
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _pick,
              icon: const Icon(Icons.calendar_today, size: 16),
              label: Text(shortDay(_date)),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: () => widget.onVisit(_date),
            icon: const Icon(Icons.check, size: 16),
            label: Text(MyListText.visit, semanticsLabel: '${widget.name} ${MyListText.visit}'),
          ),
        ],
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.card)),
      child: row,
    );
  }
}
