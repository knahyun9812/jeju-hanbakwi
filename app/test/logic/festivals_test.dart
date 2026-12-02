// 웹 web/src/lib/festivals.test.ts 와 같은 경우를 시험합니다(웹과 앱이 같은 답을 내는지).
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/logic/festivals.dart';
import 'package:jeju_hanbakwi/models/festival.dart';

import '../support.dart';

void main() {
  final sample = [
    make('spring', [4], tags: ['꽃']),
    make('winter', [12, 1], region: '서귀포시', tags: ['공연']),
    make('autumn', [10], highlights: ['방어회'], tags: ['먹거리']),
  ];
  const all = FestivalFilter();
  final popup = make('pop', [11, 12, 1], dates: const DateRange('2026-11-20', '2027-01-04'), tags: ['팝업']);
  final ended = make('ended', [10], dates: const DateRange('2026-10-01', '2026-10-31'), tags: ['팝업']);
  List<String> ids(List<Festival> list) => [for (final f in list) f.id];

  test('분류: 전체 → 분야 아홉 칸(목차 순서) → 축제 성격', () {
    expect(festivalCategories.sublist(1, 10).map((c) => c.label),
        ['전시·예술', '공연·음악', '영화·영상', '축제·행사', '체험·취미', '문화공간', '자연·야외', '전통·역사', '팝업']);
    expect(festivalCategories.sublist(10).map((c) => c.tag), ['꽃', '바다', '먹거리', '특산품']);
    expect(kindLabel(FestivalKind.performance), '공연'); // 카드 오른쪽 위 표시는 kind 그대로
    expect(genreLabel(FestivalGenre.heritage), '전통·역사');
  });

  test('서버가 genre 를 주지 않으면 kind 로 정한다(예전 서버)', () {
    expect(make('a', [1], kind: FestivalKind.sport).genre, FestivalGenre.nature);
    expect(make('b', [1], kind: FestivalKind.exhibition).genre, FestivalGenre.art);
    expect(make('c', [1], kind: FestivalKind.exhibition, genre: FestivalGenre.film).genre, FestivalGenre.film);
  });

  test('해를 넘기는 축제 · 남은 달', () {
    expect(isHeldIn(make('w', [12, 1]), 1), isTrue);
    expect(isHeldIn(make('w', [12, 1]), 2), isFalse);
    expect(monthsUntil(make('a', [4]), 4), 0);
    expect(monthsUntil(make('a', [4]), 5), 11);
    expect(monthsUntil(make('w', [12, 1]), 11), 1);
  });

  test('기간 글: 팝업은 날짜, 축제는 달, 하루 공연은 날짜 하나', () {
    expect(monthsLabel(make('a', [10])), '10월');
    expect(monthsLabel(make('a', [12, 1])), '12 ~ 1월');
    expect(periodLabel(popup), '11.20 ~ 1.4');
    expect(periodLabel(make('a', [3, 4])), '3 ~ 4월');
    expect(periodLabel(make('a', [12], dates: const DateRange('2026-12-05', '2026-12-05'))), '12.5');
    expect(lastHeldLabel(make('a', [4], lastHeld: const DateRange('2026-04-04', '2026-04-05'))), '2026년 4.4 ~ 4.5 열림');
    expect(lastHeldLabel(make('a', [4])), isNull);
  });

  test('팝업 열림 · 끝남(첫날과 마지막 날 포함), 축제는 끝나지 않음', () {
    expect(isOpenToday(popup, '2026-11-20'), isTrue);
    expect(isOpenToday(popup, '2027-01-04'), isTrue);
    expect(isOpenToday(popup, '2026-11-19'), isFalse);
    expect(isEnded(popup, '2027-01-05'), isTrue);
    expect(isEnded(make('x', [4]), '2099-12-31'), isFalse);
  });

  test('카드 표시', () {
    expect(cardBadge(popup, '2026-11-30'), '지금 열려 있어요');
    expect(cardBadge(popup, '2026-10-15'), '11.20 시작');
    expect(cardBadge(popup, '2026-06-01'), '기간 한정');
    expect(cardBadge(make('a', [11]), '2026-11-30'), '이번 달 열려요');
    expect(cardBadge(make('a', [12, 1]), '2026-11-30'), '다음 달 열려요');
    expect(cardBadge(make('a', [4]), '2026-11-30'), isNull);
  });

  group('filterFestivals', () {
    test('이번 달에 가까운 순', () {
      expect(ids(filterFestivals(sample, all, '2026-11-15')), ['winter', 'spring', 'autumn']);
    });
    test('달 · 분류 · 지역 · 즐길 거리 검색', () {
      expect(ids(filterFestivals(sample, const FestivalFilter(month: 1), '2026-11-15')), ['winter']);
      expect(ids(filterFestivals(sample, const FestivalFilter(tag: '꽃'), '2026-01-01')), ['spring']);
      expect(ids(filterFestivals(sample, const FestivalFilter(region: '서귀포시'), '2026-01-01')), ['winter']);
      expect(ids(filterFestivals(sample, const FestivalFilter(keyword: ' 방어 '), '2026-01-01')), ['autumn']);
    });
    test('끝난 팝업은 빼고, 열린 팝업은 앞에', () {
      final result = ids(filterFestivals([...sample, popup, ended], all, '2026-11-30'));
      expect(result, isNot(contains('ended')));
      expect(result.first, 'pop');
    });
    test('같은 달에 시작하는 팝업은 먼저 시작하는 것부터', () {
      final late = make('late', [12], dates: const DateRange('2026-12-05', '2026-12-25'));
      final early = make('early', [12], dates: const DateRange('2026-12-01', '2026-12-31'));
      expect(ids(filterFestivals([late, early], all, '2026-11-30')), ['early', 'late']);
    });
    test('분야(genre)로 거른다 — 날짜가 정해진 전시도 「전통·역사」면 그 칸에', () {
      final show = make('show', [12], kind: FestivalKind.exhibition, dates: const DateRange('2026-12-05', '2026-12-10'));
      final history = make('history', [12],
          kind: FestivalKind.exhibition, genre: FestivalGenre.heritage, dates: const DateRange('2026-12-05', '2026-12-10'));
      final list = [...sample, show, history, popup];
      expect(ids(filterFestivals(list, const FestivalFilter(genre: FestivalGenre.art), '2026-11-30')), ['show']);
      expect(ids(filterFestivals(list, const FestivalFilter(genre: FestivalGenre.heritage), '2026-11-30')), ['history']);
      expect(filterFestivals([...sample, show], const FestivalFilter(genre: FestivalGenre.festival), '2026-11-30'), hasLength(3));
    });
    test('언제(오늘 · 이번 주말 · 날짜) · 실내만', () {
      final concert = make('concert', [12],
          kind: FestivalKind.performance, indoor: true, dates: const DateRange('2026-12-05', '2026-12-05'));
      final busking = make('busking', [12],
          kind: FestivalKind.performance, indoor: false, dates: const DateRange('2026-12-01', '2026-12-09'));
      final list = [concert, busking, ...sample];
      expect(ids(filterFestivals(list, const FestivalFilter(when: 'weekend'), '2026-12-01')), ['busking', 'concert']);
      expect(ids(filterFestivals(list, const FestivalFilter(when: 'today'), '2026-12-01')), ['busking']);
      expect(ids(filterFestivals(list, const FestivalFilter(when: '2026-12-05', indoorOnly: true), '2026-12-01')), ['concert']);
      expect(ids(filterFestivals(list, const FestivalFilter(indoorOnly: true), '2026-12-01')), ['concert']);
    });
    test('스포츠는 2달 안에 열리는 것만', () {
      final swim = make('swim', [1], kind: FestivalKind.sport, lastHeld: const DateRange('2026-01-01', '2026-01-01'));
      final walk = make('walk', [3], kind: FestivalKind.sport, lastHeld: const DateRange('2026-03-28', '2026-03-29'));
      expect(ids(filterFestivals([swim, walk], all, '2026-12-02')), ['swim']);
      expect(ids(filterFestivals([swim, walk], all, '2027-02-01')), ['walk']);
    });
    test('맞는 곳이 없으면 빈 목록', () {
      expect(filterFestivals(sample, const FestivalFilter(month: 7), '2026-01-01'), isEmpty);
    });
  });

  test('copyWith: 함수로 넘긴 칸만 null 로 비운다', () {
    const f = FestivalFilter(genre: FestivalGenre.popup, month: 3, keyword: '방어');
    final g = f.copyWith(month: () => null);
    expect(g.month, isNull);
    expect(g.genre, FestivalGenre.popup);
    expect(g.keyword, '방어');
  });

  test('포스터 · 사진 출처', () {
    const img = FestivalImage(
        src: 'https://x/a_t.jpg', alt: '', license: '공공데이터', page: 'https://www.jeju.go.kr/jejuculture/index.htm');
    expect(isPoster(make('a', [1], kind: FestivalKind.performance, image: img)), isTrue);
    expect(isPoster(make('a', [1], kind: FestivalKind.festival, image: img)), isFalse);
    expect(isPoster(make('a', [1], kind: FestivalKind.exhibition)), isFalse);
    expect(photoSource(img), '제주특별자치도');
    const wiki = FestivalImage(src: '', alt: '', license: 'CC0', page: 'https://commons.wikimedia.org/wiki/File:x.jpg');
    expect(photoSource(wiki), 'Wikimedia Commons');
  });

  group('문화공간(늘 열린 곳)', () {
    final book = make('book', [for (var m = 1; m <= 12; m++) m], kind: FestivalKind.space);
    test('기간 글 · 카드 표시는 상시 운영, 끝나지 않음, 칸은 문화공간', () {
      expect(periodLabel(book), '상시 운영');
      expect(cardBadge(book, '2026-12-02'), '언제든 열려 있어요');
      expect(isEnded(book, '2027-12-31'), isFalse);
      expect(book.genre, FestivalGenre.space);
    });
    test('전체 목록에서는 행사 뒤에, 오늘 조건에서도 늘 열린 곳으로', () {
      final list = [book, make('show', [12], kind: FestivalKind.exhibition, dates: const DateRange('2026-12-01', '2026-12-20'))];
      expect(filterFestivals(list, const FestivalFilter(), '2026-12-02').last.id, 'book');
      expect(filterFestivals(list, const FestivalFilter(when: 'today'), '2026-12-02').map((f) => f.id), contains('book'));
    });
  });
}
