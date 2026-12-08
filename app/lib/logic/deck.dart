/// 문화생활 탭 카드 묶음: 한 장에 위아래 두 카드씩(웹 lib/deck.ts 의 pairs · pairCounter 와 같음).
library;

/// [a, b, c] → [[a, b], [c]]
List<List<T>> pairs<T>(List<T> items) => [
  for (var i = 0; i < items.length; i += 2) items.sublist(i, i + 2 > items.length ? items.length : i + 2),
];

/// 두 장씩 묶은 묶음의 번호: page 0 · 12곳 → "1–2 / 12", 마지막이 한 장이면 "11 / 11"
String pairCounter(int page, int count) {
  if (count == 0) return '0 / 0';
  final first = page * 2 + 1;
  final last = first + 1 > count ? count : first + 1;
  return first == last ? '$first / $count' : '$first–$last / $count';
}
