// 방문 후기 자료 모양(docs/api.md 「후기」 절). 서버 JSON 을 그대로 옮기기만 하고, 계산은 logic/reviews.dart 에 둡니다.

/// 후기를 남길 수 있는 두 종류: 문화생활(festival) · 특별한 제주(local)
enum ReviewKind { festival, local }

/// 후기 하나. 별점은 없고 글 + 감정 이모지 하나(없어도 됨) + 제주어 태그 여러 개
class Review {
  const Review({
    required this.id,
    required this.body,
    required this.author,
    required this.createdAt,
    this.emotion,
    this.tags = const [],
    this.mine = false,
    this.edited = false,
  });

  final int id;
  final String body;
  final String? emotion;
  final List<String> tags;

  /// 이메일 앞 두 글자 + ** (서버가 가려서 줌)
  final String author;

  /// 로그인해서 받았을 때 내 글인지
  final bool mine;
  final String createdAt;
  final bool edited;

  factory Review.fromJson(Map<String, dynamic> json) => Review(
    id: (json['id'] as num).toInt(),
    body: json['body'] as String? ?? '',
    emotion: json['emotion'] as String?,
    tags: [for (final t in json['tags'] as List? ?? const []) t as String],
    author: json['author'] as String? ?? '',
    mine: json['mine'] as bool? ?? false,
    createdAt: json['created_at'] as String? ?? '',
    edited: json['edited'] as bool? ?? false,
  );
}

/// GET /reviews 의 답: 후기 목록 + 감정 · 태그를 모아 센 수
class ReviewList {
  const ReviewList({
    this.items = const [],
    this.nextCursor,
    this.total = 0,
    this.emotions = const {},
    this.tags = const {},
  });

  /// 받은 한 묶음(로그인했으면 내 글이 맨 앞)
  final List<Review> items;

  /// 다음 묶음의 cursor. null 이면 마지막 묶음
  final int? nextCursor;

  /// 그곳 후기 전체 수(묶음의 수가 아님). 감정 · 태그도 전체로 셉니다.
  final int total;
  final Map<String, int> emotions;
  final Map<String, int> tags;

  static Map<String, int> _counts(Object? raw) => {
    if (raw is Map)
      for (final e in raw.entries)
        if (e.value is num) e.key as String: (e.value as num).toInt(),
  };

  factory ReviewList.fromJson(Map<String, dynamic> json) => ReviewList(
    items: [for (final r in json['items'] as List? ?? const []) Review.fromJson(r as Map<String, dynamic>)],
    nextCursor: (json['next_cursor'] as num?)?.toInt(),
    total: (json['total'] as num?)?.toInt() ?? 0,
    emotions: _counts(json['emotions']),
    tags: _counts(json['tags']),
  );
}

class EmotionOption {
  const EmotionOption(this.key, this.emoji, this.label);
  final String key;
  final String emoji;
  final String label;
}

class TagOption {
  const TagOption(this.word, this.meaning);
  final String word;
  final String meaning;
}

/// GET /reviews/options — 감정 · 제주어 태그 목록과 길이 · 태그 수 제한(화면에 목록을 따로 적지 않으려고 서버에서 받음)
class ReviewOptions {
  const ReviewOptions({required this.emotions, required this.tags, this.maxLength = 300, this.maxTags = 5});

  final List<EmotionOption> emotions;
  final List<TagOption> tags;
  final int maxLength;
  final int maxTags;

  factory ReviewOptions.fromJson(Map<String, dynamic> json) => ReviewOptions(
    emotions: [
      for (final e in json['emotions'] as List? ?? const [])
        EmotionOption(e['key'] as String, e['emoji'] as String, e['label'] as String),
    ],
    tags: [
      for (final t in json['tags'] as List? ?? const []) TagOption(t['word'] as String, t['meaning'] as String? ?? ''),
    ],
    maxLength: (json['max_length'] as num?)?.toInt() ?? 300,
    maxTags: (json['max_tags'] as num?)?.toInt() ?? 5,
  );
}
