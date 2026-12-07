// 목록 아래 「더 보기」 단추. 다음 묶음이 없으면(next_cursor 가 null) 그리지 않고,
// 받는 중에는 잠가 두 번 눌러도 한 번만 받게 하며, 실패하면 받은 목록은 그대로 두고 「다시 시도」를 보입니다.
// 상태는 hooks/usePagedList.ts · useReviews.ts 가 갖고, 여기는 받은 값대로 그리기만 합니다.
import { PAGING_TEXT } from "@/lib/brand";

type Props = {
  hasMore: boolean;
  more: "idle" | "loading" | "error";
  onMore: () => void;
  shown: number;
  total: number;
};

export function LoadMore({ hasMore, more, onMore, shown, total }: Props) {
  if (!hasMore) return null;
  const loading = more === "loading";
  return (
    <div className="flex flex-col items-center gap-2 pt-2">
      <p className="text-xs text-muted">{PAGING_TEXT.shown(shown, total)}</p>
      {more === "error" && (
        <p role="alert" className="text-sm font-semibold text-primary-dark">
          {PAGING_TEXT.moreError}
        </p>
      )}
      <button
        type="button"
        onClick={onMore}
        disabled={loading}
        aria-busy={loading}
        className="rounded-pill border border-line bg-surface px-6 py-2 text-sm font-bold hover:bg-sky disabled:opacity-60"
      >
        {loading ? PAGING_TEXT.loadingMore : more === "error" ? PAGING_TEXT.retry : PAGING_TEXT.more}
      </button>
    </div>
  );
}
