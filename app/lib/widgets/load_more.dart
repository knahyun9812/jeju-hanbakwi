import 'package:flutter/material.dart';

import '../brand.dart';
import '../controllers/paged_list_controller.dart' show MoreStatus;
import '../theme.dart';

/// 목록 아래 「더 보기」 단추(웹 components/LoadMore.tsx). 다음 묶음이 없으면(next_cursor 가 null) 그리지 않고,
/// 받는 중에는 잠가 두 번 눌러도 한 번만 받게 하며, 실패하면 받은 목록은 그대로 두고 「다시 시도」를 보입니다.
class LoadMoreButton extends StatelessWidget {
  const LoadMoreButton({
    super.key,
    required this.hasMore,
    required this.more,
    required this.onMore,
    required this.shown,
    required this.total,
  });

  final bool hasMore;
  final MoreStatus more;
  final VoidCallback onMore;
  final int shown;
  final int total;

  @override
  Widget build(BuildContext context) {
    if (!hasMore) return const SizedBox.shrink();
    final loading = more == MoreStatus.loading;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: [
          Text(PagingText.shown(shown, total), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          if (more == MoreStatus.error) ...[
            const SizedBox(height: 4),
            const Text(
              PagingText.moreError,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.primaryDark),
            ),
          ],
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: loading ? null : onMore,
            child: Text(
              loading
                  ? PagingText.loadingMore
                  : more == MoreStatus.error
                  ? PagingText.retry
                  : PagingText.more,
            ),
          ),
        ],
      ),
    );
  }
}
