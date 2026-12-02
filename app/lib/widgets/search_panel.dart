import 'package:flutter/material.dart';

import '../logic/festivals.dart';
import '../theme.dart';

/// 세 칸 검색판: 어디로(지역) · 무엇을(이름 · 즐길 거리) · 언제(달) + 「이번 달 축제」.
/// 웹 components/FestivalSearchPanel.tsx 와 같은 칸입니다. 값은 받은 그대로 그리고 바뀌면 알려 주기만 합니다.
class SearchPanel extends StatefulWidget {
  const SearchPanel({
    super.key,
    required this.region,
    required this.keyword,
    required this.month,
    required this.currentMonth,
    required this.onRegion,
    required this.onKeyword,
    required this.onMonth,
  });

  final String region;
  final String keyword;
  final int? month;
  final int currentMonth;
  final ValueChanged<String> onRegion;
  final ValueChanged<String> onKeyword;
  final ValueChanged<int?> onMonth;

  @override
  State<SearchPanel> createState() => _SearchPanelState();
}

class _SearchPanelState extends State<SearchPanel> {
  late final _keyword = TextEditingController(text: widget.keyword);

  @override
  void didUpdateWidget(SearchPanel old) {
    super.didUpdateWidget(old);
    // 밖에서 검색어가 바뀌면(조건 지우기, 홈에서 검색) 입력 칸도 맞춥니다.
    if (widget.keyword != _keyword.text) _keyword.text = widget.keyword;
  }

  @override
  void dispose() {
    _keyword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final thisMonthOn = widget.month == widget.currentMonth;
    return Card(
      child: Column(
        children: [
          _Cell(
            icon: Icons.place_outlined,
            label: '어디로',
            child: DropdownButton<String>(
              value: widget.region,
              isExpanded: true,
              isDense: true,
              underline: const SizedBox.shrink(),
              items: [
                for (final r in festivalRegions) DropdownMenuItem(value: r, child: Text(r == '전체' ? '제주 전체' : r)),
              ],
              onChanged: (r) => widget.onRegion(r ?? '전체'),
            ),
          ),
          const Divider(height: 1, color: AppColors.line),
          _Cell(
            icon: Icons.search,
            label: '무엇을',
            child: TextField(
              controller: _keyword,
              onChanged: widget.onKeyword, // 입력하는 즉시 걸러집니다.
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: '방어, 캐릭터, 굿즈, 축제 이름…',
                isDense: true,
                filled: false,
                contentPadding: EdgeInsets.symmetric(vertical: 4),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
          const Divider(height: 1, color: AppColors.line),
          _Cell(
            icon: Icons.calendar_month_outlined,
            label: '언제',
            child: Row(
              children: [
                Expanded(
                  child: DropdownButton<int?>(
                    value: widget.month,
                    isExpanded: true,
                    isDense: true,
                    underline: const SizedBox.shrink(),
                    items: [
                      const DropdownMenuItem<int?>(value: null, child: Text('모든 달')),
                      for (var m = 1; m <= 12; m++) DropdownMenuItem<int?>(value: m, child: Text('$m월')),
                    ],
                    onChanged: widget.onMonth,
                  ),
                ),
                const SizedBox(width: 8),
                thisMonthOn
                    ? FilledButton(onPressed: () => widget.onMonth(null), child: const Text('이번 달 축제'))
                    : OutlinedButton(onPressed: () => widget.onMonth(widget.currentMonth), child: const Text('이번 달 축제')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.icon, required this.label, required this.child});
  final IconData icon;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 12, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 14),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 2),
          DefaultTextStyle.merge(style: const TextStyle(fontSize: 14, color: AppColors.muted), child: child),
        ],
      ),
    );
  }
}
