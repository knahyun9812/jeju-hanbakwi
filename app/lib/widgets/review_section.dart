// 상세 화면 아래 「방문 후기」 칸(문화생활 · 특별한 제주가 함께 씀). 상태는 ReviewsController, 여기는 그리기만 합니다.
// 순서: 제목 → 모은 감정 · 태그 → 쓰기 자리(로그인 · 다녀온 곳 아님 · 쓰기 칸) → 안내 한 줄 → 후기 목록
import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../controllers/reviews_controller.dart';
import '../logic/reviews.dart';
import '../models/review.dart';
import '../theme.dart';
import 'load_more.dart';
import 'consent_box.dart';
import 'local_place_card.dart' show TagPill;

const _small = TextStyle(fontSize: 12, color: AppColors.muted);

class ReviewSection extends StatefulWidget {
  const ReviewSection({
    super.key,
    required this.kind,
    required this.placeId,
    required this.color,
    this.scrollHere = false,
  });

  final ReviewKind kind;
  final String placeId;

  /// 강조색(분야 · 칸 색)
  final Color color;

  /// 나만의 리스트 「후기 쓰기」로 왔으면 불러온 뒤 이 칸까지 내려 줍니다.
  final bool scrollHere;

  @override
  State<ReviewSection> createState() => _ReviewSectionState();
}

class _ReviewSectionState extends State<ReviewSection> {
  ReviewsController? _c;

  /// 로그인 안내 창에서 「구글로 로그인」을 눌렀는데 아직 동의 전이면 동의 칸을 보여 줍니다.
  bool _askConsent = false;
  final _headKey = GlobalKey();
  bool _scrolled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c == null) {
      final scope = AppScope.of(context);
      _c = ReviewsController(
        api: scope.api,
        login: scope.login,
        visited: scope.visited,
        kind: widget.kind,
        placeId: widget.placeId,
      )..load();
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  void _maybeScroll() {
    if (!widget.scrollHere || _scrolled || _c!.status == ReviewsStatus.loading) return;
    _scrolled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final head = _headKey.currentContext;
      if (head != null && head.mounted) Scrollable.ensureVisible(head, duration: const Duration(milliseconds: 300));
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = _c!;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        _maybeScroll();
        return Column(
          key: const ValueKey('reviews'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              key: _headKey,
              padding: const EdgeInsets.only(left: 8),
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: widget.color, width: 4)),
              ),
              child: Text(
                c.status == ReviewsStatus.ready
                    ? '${ReviewText.heading} ${ReviewText.count(c.list.total)}'
                    : ReviewText.heading,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 12),
            ...switch (c.status) {
              ReviewsStatus.ready => _summary(c),
              _ => const <Widget>[],
            },
            // 쓰기 칸은 목록을 못 받아도(서버 503 · 꺼짐) 누구에게나 보입니다. 막는 것은 「남기기」를 누를 때 안내
            if (_askConsent)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ConsentBox(
                  onCancel: () => setState(() => _askConsent = false),
                  onAgree: () async {
                    await AppScope.of(context).consent.agree();
                    setState(() => _askConsent = false);
                    c.signIn();
                  },
                ),
              ),
            if (c.mine == null || c.editing) _ReviewForm(c: c, color: widget.color, onSubmit: () => _submit(c)),
            if (c.notice != null) ...[
              const SizedBox(height: 8),
              Text(
                c.notice!,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: c.noticeIsError ? AppColors.primaryDark : AppColors.secondary,
                ),
              ),
            ],
            const SizedBox(height: 12),
            ...switch (c.status) {
              ReviewsStatus.loading => [
                const Row(
                  children: [
                    SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                    SizedBox(width: 8),
                    Text(ReviewText.loading, style: _small),
                  ],
                ),
              ],
              // 진짜 오류(503 · 서버 꺼짐)만 이렇게. 후기 0개는 아래 빈 안내
              ReviewsStatus.error => [
                Row(
                  children: [
                    const Icon(Icons.cloud_off, size: 18, color: AppColors.muted),
                    const SizedBox(width: 6),
                    Expanded(child: Text(c.loadError ?? ReviewText.loadError, style: const TextStyle(fontSize: 14))),
                    TextButton(onPressed: c.load, child: const Text(ReviewText.retry)),
                  ],
                ),
              ],
              ReviewsStatus.ready => [
                if (c.list.items.isEmpty)
                  const Text(ReviewText.empty, style: TextStyle(fontSize: 14, color: AppColors.muted))
                else
                  for (final r in c.list.items) _ReviewCard(review: r, c: c, onConfirm: _confirm),
                LoadMoreButton(
                  hasMore: c.hasMore,
                  more: c.more,
                  onMore: c.loadMore,
                  shown: c.list.items.length,
                  total: c.list.total,
                ),
              ],
            },
          ],
        );
      },
    );
  }

  /// 감정 · 태그를 모아 센 수(후기가 있을 때만)
  List<Widget> _summary(ReviewsController c) {
    final options = c.options;
    if (options == null) return const [];
    final emotions = countsInOrder(c.list.emotions, [for (final e in options.emotions) e.key]);
    final tags = countsInOrder(c.list.tags, [for (final t in options.tags) t.word]);
    if (emotions.isEmpty && tags.isEmpty) return const [];
    return [
      Wrap(
        spacing: 6,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text('${ReviewText.summaryHint} ', style: _small),
          for (final (key, n) in emotions) _Count('${c.emojiOf(key)} $n'),
          for (final (word, n) in tags) _Count('#$word $n'),
        ],
      ),
      const SizedBox(height: 12),
    ];
  }

  /// 「남기기」: 로그인했으면 바로 올리고, 안 했으면 로그인 안내 창(쓴 글은 그대로 둠)
  Future<void> _submit(ReviewsController c) async {
    if (await c.submit() != ReviewMode.login || !mounted) return;
    final goLogin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(ReviewText.needLogin),
        content: const Text(ReviewText.loginWhy),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text(ReviewText.cancel)),
          FilledButton.icon(
            onPressed: () => Navigator.pop(context, true),
            icon: const Icon(Icons.login, size: 18),
            label: const Text(ReviewText.loginButton),
          ),
        ],
      ),
    );
    if (goLogin != true || !mounted) return;
    // 개인정보 동의 전이면 동의 칸부터(도움말 AI 와 같은 흐름)
    AppScope.of(context).consent.agreed ? c.signIn() : setState(() => _askConsent = true);
  }

  Future<bool> _confirm(String message, String action) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(message),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text(ReviewText.cancel)),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(action)),
          ],
        ),
      ) ??
      false;
}

/// 모아 센 수 한 알(😍 2 · #곱닥하다 1)
class _Count extends StatelessWidget {
  const _Count(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: AppColors.surface,
      border: Border.all(color: AppColors.line),
      borderRadius: BorderRadius.circular(AppRadius.pill),
    ),
    child: Text(text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
  );
}

/// 쓰기 · 고치기 칸: 글 → 감정 하나 → 제주어 태그 → 남기기
class _ReviewForm extends StatefulWidget {
  const _ReviewForm({required this.c, required this.color, required this.onSubmit});
  final ReviewsController c;
  final Color color;
  final VoidCallback onSubmit;

  @override
  State<_ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends State<_ReviewForm> {
  late final _text = TextEditingController(text: widget.c.body);

  @override
  void initState() {
    super.initState();
    widget.c.addListener(_sync);
  }

  /// 남긴 뒤 비워지거나 고치기로 채워지면 입력칸도 맞춥니다(알림을 받을 때 바꿔야 안전).
  void _sync() {
    if (widget.c.body != _text.text) _text.text = widget.c.body;
  }

  @override
  void dispose() {
    widget.c.removeListener(_sync);
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    // 감정 · 태그 목록을 못 받았으면(서버 꺼짐) 글 칸만 그립니다
    final options = c.options;
    final long = c.problem == BodyProblem.long;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            c.editing ? ReviewText.editHeading : ReviewText.writeHeading,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _text,
            readOnly: c.sending,
            onChanged: c.setBody,
            minLines: 2,
            maxLines: 5,
            style: const TextStyle(fontSize: 14),
            decoration: const InputDecoration(
              hintText: ReviewText.placeholder,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            long ? ReviewText.tooLong(c.maxLength) : ReviewText.length(c.body.trim().runes.length, c.maxLength),
            textAlign: TextAlign.right,
            style: long ? _small.copyWith(color: AppColors.primaryDark, fontWeight: FontWeight.bold) : _small,
          ),
          if (options != null) ...[
          const SizedBox(height: 8),
          const Text(ReviewText.emotionLabel, style: _small),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final e in options.emotions)
                ChoiceChip(
                  label: Text('${e.emoji} ${e.label}'),
                  selected: c.emotion == e.key,
                  onSelected: (_) => c.pickEmotion(e.key),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(ReviewText.tagLabel(c.maxTags), style: _small),
          const SizedBox(height: 4),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final t in options.tags)
                Tooltip(
                  message: t.meaning,
                  child: FilterChip(
                    label: Text(t.word),
                    selected: c.tags.contains(t.word),
                    // 다 골랐으면 고르지 않은 태그는 누를 수 없게
                    onSelected: c.tags.contains(t.word) || c.tags.length < c.maxTags ? (_) => c.tapTag(t.word) : null,
                    visualDensity: VisualDensity.compact,
                  ),
                ),
            ],
          ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              if (c.editing) TextButton(onPressed: c.cancelEdit, child: const Text(ReviewText.cancel)),
              if (!c.editing && c.token != null)
                TextButton(
                  onPressed: c.signOut,
                  child: const Text(ReviewText.logout, style: _small),
                ),
              const Spacer(),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: widget.color),
                onPressed: c.submittable ? widget.onSubmit : null,
                child: Text(c.editing ? ReviewText.save : ReviewText.submit),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 후기 한 장: 감정 · 쓴 사람 · 날짜 → 글 → 태그 → (내 글) 수정 · 삭제 / (남의 글) 신고
class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review, required this.c, required this.onConfirm});
  final Review review;
  final ReviewsController c;
  final Future<bool> Function(String message, String action) onConfirm;

  @override
  Widget build(BuildContext context) {
    final r = review;
    final emoji = c.emojiOf(r.emotion);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: r.mine
          ? RoundedRectangleBorder(
              side: const BorderSide(color: AppColors.secondary),
              borderRadius: BorderRadius.circular(AppRadius.card),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (emoji.isNotEmpty) ...[Text(emoji, style: const TextStyle(fontSize: 20)), const SizedBox(width: 6)],
                Text(
                  r.mine ? ReviewText.mineLabel : r.author,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: r.mine ? AppColors.secondary : AppColors.ink,
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(child: Text('${reviewDay(r.createdAt)} ${r.edited ? ReviewText.edited : ''}', style: _small)),
                if (r.mine) ...[
                  _Action(ReviewText.edit, onTap: c.sending ? null : c.startEdit),
                  _Action(
                    ReviewText.delete,
                    onTap: c.sending
                        ? null
                        : () async {
                            if (await onConfirm(ReviewText.deleteConfirm, ReviewText.delete)) c.deleteMine();
                          },
                  ),
                ] else
                  _Action(
                    ReviewText.report,
                    onTap: () async {
                      // 로그인 전이면 묻지 않고 바로 안내
                      if (c.token == null || await onConfirm(ReviewText.reportConfirm, ReviewText.report)) {
                        c.report(r.id);
                      }
                    },
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Text(r.body, style: const TextStyle(fontSize: 14)),
            ),
            if (r.tags.isNotEmpty) ...[
              const SizedBox(height: 6),
              Wrap(spacing: 6, runSpacing: 6, children: [for (final t in r.tags) TagPill('#$t')]),
            ],
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action(this.label, {required this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onTap,
    style: TextButton.styleFrom(
      foregroundColor: AppColors.muted,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      minimumSize: const Size(0, 32),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    ),
    child: Text(label, style: const TextStyle(fontSize: 12, decoration: TextDecoration.underline)),
  );
}
