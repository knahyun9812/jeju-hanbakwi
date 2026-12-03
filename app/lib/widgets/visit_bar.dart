import 'package:flutter/material.dart';

import '../brand.dart';
import '../logic/when.dart' show shortDay;
import '../theme.dart';

/// 나만의 리스트 카드 아래 한 줄(웹 components/VisitBar.tsx 와 같음).
/// 가고 싶은 곳이면 날짜를 골라 「다녀왔어요」, 다녀온 곳이면 다녀온 날 + 「되돌리기」.
/// 날짜는 기본이 오늘이고, 앞으로의 날은 고를 수 없게 합니다(다녀온 날이므로).
/// 가고 싶은 곳에는 위에 「갈 날」 줄을 더 둡니다: 고르면 바로 저장되고(내 캘린더에 찍힘), 지난 날은 고를 수 없습니다.
/// 갈 날이 오늘이거나 지났으면 다녀온 날의 기본값을 그날로 둡니다(계획대로 다녀왔을 때 한 번에 누르게).
class VisitBar extends StatefulWidget {
  const VisitBar({
    super.key,
    required this.name,
    required this.today,
    required this.onVisit,
    required this.onUndo,
    required this.onPlan,
    required this.onClearPlan,
    this.visitedOn,
    this.planOn,
  });

  final String name;
  final String today;

  /// 다녀온 날. 없으면 아직 가고 싶은 곳
  final String? visitedOn;
  final ValueChanged<String> onVisit;
  final VoidCallback onUndo;

  /// 갈 날. 없으면 아직 안 정함
  final String? planOn;
  final ValueChanged<String> onPlan;
  final VoidCallback onClearPlan;

  @override
  State<VisitBar> createState() => _VisitBarState();
}

class _VisitBarState extends State<VisitBar> {
  String? _picked;

  String get _date {
    final plan = widget.planOn;
    return _picked ?? (plan != null && plan.compareTo(widget.today) <= 0 ? plan : widget.today);
  }

  /// 갈 날 고르기: 오늘부터 2년 뒤까지. 고르면 바로 저장합니다.
  Future<void> _pickPlan() async {
    final today = DateTime.parse(widget.today);
    final plan = widget.planOn;
    final initial = plan != null && plan.compareTo(widget.today) >= 0 ? DateTime.parse(plan) : today;
    final chosen = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: DateTime(today.year + 2, today.month, today.day),
      helpText: MyListText.planDate,
    );
    if (chosen == null) return;
    widget.onPlan(chosen.toIso8601String().substring(0, 10));
  }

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
      final planOn = widget.planOn;
      row = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SizedBox(
                width: 64,
                child: Row(
                  children: [
                    Icon(Icons.event, size: 14, color: AppColors.primary),
                    SizedBox(width: 4),
                    Text(
                      MyListText.planDate,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: OutlinedButton(
                  onPressed: _pickPlan,
                  style: planOn == null
                      ? null
                      : OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.primary)),
                  child: Text(
                    planOn == null ? MyListText.planPick : shortDay(planOn),
                    semanticsLabel: '${widget.name} ${MyListText.planDate}',
                  ),
                ),
              ),
              if (planOn != null)
                IconButton(
                  onPressed: widget.onClearPlan,
                  icon: const Icon(Icons.close, size: 18),
                  tooltip: '${widget.name} ${MyListText.planClear}',
                  color: AppColors.muted,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const SizedBox(
                width: 64,
                child: Text(MyListText.visitDate, style: TextStyle(fontSize: 12, color: AppColors.muted)),
              ),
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
