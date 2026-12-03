import 'package:flutter/material.dart';

import '../brand.dart';
import '../logic/calendar.dart';
import '../logic/when.dart' show shortDay;
import '../theme.dart';

/// 내 캘린더(웹 components/MyCalendar.tsx 와 같음): 한 달 칸에 가고 싶은 곳의 행사 기간(띠) · 갈 날(주황 점) · 다녀온 날(체크)을 찍고,
/// 날짜를 누르면 아래에 그날의 곳 목록을 보여 줍니다. 계산은 logic/calendar.dart 의 순수 함수가 합니다.
/// 띠는 한 주 안에서 칸마다 같은 높이(줄)에 그려서 여러 날에 걸친 기간이 이어져 보이게 합니다. 칸이 좁아 3줄까지만 그리고 나머지는 "+n".
class MyCalendar extends StatefulWidget {
  const MyCalendar({super.key, required this.input, required this.today, required this.onOpen});

  final CalendarInput input;
  final String today;

  /// 목록의 곳을 누르면 그 상세로
  final ValueChanged<String> onOpen;

  @override
  State<MyCalendar> createState() => _MyCalendarState();
}

const _week = ['일', '월', '화', '수', '목', '금', '토'];
const _maxLanes = 3;
final _band = AppColors.secondary.withValues(alpha: 0.5);

String _typeLabel(DayItemType type) => switch (type) {
  DayItemType.visit => MyListText.dayVisit,
  DayItemType.plan => MyListText.dayPlan,
  DayItemType.period => MyListText.dayPeriod,
};

class _MyCalendarState extends State<MyCalendar> {
  String? _month;
  String? _day;

  String get month => _month ?? monthOf(widget.today);

  /// 고른 날. 안 골랐으면 이번 달일 때만 오늘
  String? get selected => _day ?? (monthOf(widget.today) == month ? widget.today : null);

  void _go(int n) => setState(() {
    _month = shiftMonth(month, n);
    _day = null;
  });

  @override
  Widget build(BuildContext context) {
    final calendar = _calendar();
    final list = _dayList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(MyListText.calendarHeading, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        const Text(MyListText.calendarHint, style: TextStyle(fontSize: 12, color: AppColors.muted)),
        const SizedBox(height: 12),
        // 넓은 화면에서는 달력과 그날 목록을 나란히(달력이 지나치게 넓어지지 않게)
        LayoutBuilder(
          builder: (context, constraints) => constraints.maxWidth >= 900
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: calendar),
                    const SizedBox(width: 24),
                    Expanded(flex: 2, child: list),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [calendar, const SizedBox(height: 16), list],
                ),
        ),
      ],
    );
  }

  Widget _calendar() {
    final isThisMonth = monthOf(widget.today) == month;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(onPressed: () => _go(-1), icon: const Icon(Icons.chevron_left), tooltip: MyListText.prevMonth),
              Expanded(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  children: [
                    Text(MyListText.monthTitle(month), style: const TextStyle(fontWeight: FontWeight.w800)),
                    if (!isThisMonth)
                      OutlinedButton(
                        onPressed: () => setState(() {
                          _month = null;
                          _day = null;
                        }),
                        style: OutlinedButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                        child: const Text(MyListText.thisMonth),
                      ),
                  ],
                ),
              ),
              IconButton(onPressed: () => _go(1), icon: const Icon(Icons.chevron_right), tooltip: MyListText.nextMonth),
            ],
          ),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              _legend(Container(width: 16, height: 6, decoration: _bandBox(true, true)), MyListText.dayPeriod),
              _legend(const _PlanDot(), MyListText.dayPlan),
              _legend(const Icon(Icons.check, size: 12, color: AppColors.ink), MyListText.dayVisit),
            ],
          ),
          const SizedBox(height: 8),
          ExcludeSemantics(
            child: Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: Text(
                      _week[i],
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: i == 0 ? AppColors.primary : AppColors.muted),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          for (final week in monthGrid(month))
            Row(
              children: [
                for (var col = 0; col < 7; col++)
                  Expanded(
                    child: week[col] == null
                        ? Container(
                            height: 64,
                            decoration: const BoxDecoration(
                              border: Border(top: BorderSide(color: AppColors.line)),
                            ),
                          )
                        : _cell(week[col]!, col, _weekBands(week)),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  /// 주마다 띠 줄 나누기(그 주의 첫날 ~ 마지막 날)
  List<PeriodBand> _weekBands(List<String?> week) {
    final days = week.whereType<String>().toList();
    return periodBands(days.first, days.last, widget.input);
  }

  Widget _legend(Widget mark, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      mark,
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
    ],
  );

  BoxDecoration _bandBox(bool left, bool right) => BoxDecoration(
    color: _band,
    borderRadius: BorderRadius.horizontal(
      left: Radius.circular(left ? AppRadius.pill : 0),
      right: Radius.circular(right ? AppRadius.pill : 0),
    ),
  );

  Widget _cell(String day, int col, List<PeriodBand> bands) {
    final here = dayItems(day, widget.input);
    final plan = here.any((i) => i.type == DayItemType.plan);
    final visit = here.any((i) => i.type == DayItemType.visit);
    final dayBands = [
      for (final b in bands)
        if (b.start.compareTo(day) <= 0 && day.compareTo(b.end) <= 0) b,
    ];
    final hidden = dayBands.where((b) => b.lane >= _maxLanes).length;
    final counts = [
      for (final type in DayItemType.values)
        if (here.where((i) => i.type == type).isNotEmpty)
          '${_typeLabel(type)} ${here.where((i) => i.type == type).length}',
    ];
    final isSelected = selected == day;
    final isToday = day == widget.today;
    return Semantics(
      button: true,
      selected: isSelected,
      label: [shortDay(day), ...counts].join(', '),
      excludeSemantics: true,
      child: InkWell(
        onTap: () => setState(() {
          _month = month;
          _day = day;
        }),
        child: Container(
          height: 64,
          padding: const EdgeInsets.only(top: 4),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.sky : null,
            border: const Border(top: BorderSide(color: AppColors.line)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: isSelected ? AppColors.ink : null, shape: BoxShape.circle),
                  child: Text(
                    '${int.parse(day.substring(8))}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected || isToday ? FontWeight.w900 : FontWeight.w400,
                      color: isSelected
                          ? Colors.white
                          : (isToday || col == 0)
                          ? AppColors.primary
                          : AppColors.ink,
                    ),
                  ),
                ),
              ),
              for (var lane = 0; lane < _maxLanes; lane++) _bandSegment(day, col, dayBands, lane),
              const SizedBox(height: 2),
              SizedBox(
                height: 12,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (plan) const _PlanDot(),
                    if (plan && visit) const SizedBox(width: 2),
                    if (visit) const Icon(Icons.check, size: 11, color: AppColors.ink),
                    if (hidden > 0)
                      Text('+$hidden', style: const TextStyle(fontSize: 10, color: AppColors.muted, height: 1)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bandSegment(String day, int col, List<PeriodBand> dayBands, int lane) {
    PeriodBand? band;
    for (final b in dayBands) {
      if (b.lane == lane) band = b;
    }
    if (band == null) return const SizedBox(height: 6);
    final left = band.start == day || col == 0;
    final right = band.end == day || col == 6;
    return Container(
      height: 4,
      margin: EdgeInsets.only(top: 2, left: left ? 4 : 0, right: right ? 4 : 0),
      decoration: _bandBox(left, right),
    );
  }

  Widget _dayList() {
    final day = selected;
    if (day == null) {
      return const Text(MyListText.pickDay, style: TextStyle(fontSize: 14, color: AppColors.muted));
    }
    final items = dayItems(day, widget.input);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(shortDay(day), style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        if (items.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(color: AppColors.line),
            ),
            child: const Text(MyListText.dayEmpty, textAlign: TextAlign.center),
          )
        else
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  side: const BorderSide(color: AppColors.line),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => widget.onOpen(item.id),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Row(
                      children: [
                        _Badge(item.type),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                        const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
                      ],
                    ),
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

class _PlanDot extends StatelessWidget {
  const _PlanDot();

  @override
  Widget build(BuildContext context) => Container(
    width: 8,
    height: 8,
    decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
  );
}

/// 목록 줄 앞의 종류 배지: 다녀온 날(ink) · 갈 날(primary) · 행사 기간(옅은 secondary)
class _Badge extends StatelessWidget {
  const _Badge(this.type);
  final DayItemType type;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (type) {
      DayItemType.visit => (AppColors.ink, Colors.white),
      DayItemType.plan => (AppColors.primary, Colors.white),
      DayItemType.period => (AppColors.secondary.withValues(alpha: 0.15), AppColors.secondary),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Text(
        _typeLabel(type),
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: foreground),
      ),
    );
  }
}
