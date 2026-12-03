// 서버에서 자료를 불러오는 동안 · 실패했을 때 보여 주는 안내 상자. 지도 · 목록이 함께 씁니다.
import type { LoadStatus } from "@/hooks/useFestivals";
import { FESTIVAL_TEXT } from "@/lib/brand";

type Props = {
  status: Exclude<LoadStatus, "ready">;
  onRetry: () => void;
  /** 문구를 바꿀 때(특별한 제주). 없으면 문화생활 문구 */
  loadingText?: string;
  errorText?: string;
};

export function LoadState({ status, onRetry, loadingText = FESTIVAL_TEXT.loading, errorText = FESTIVAL_TEXT.loadError }: Props) {
  if (status === "loading") {
    return (
      <p role="status" className="rounded-card border border-line bg-surface p-8 text-center text-sm text-muted">
        {loadingText}
      </p>
    );
  }
  return (
    <div role="alert" className="space-y-3 rounded-card border border-dashed border-line bg-surface p-8 text-center">
      <p className="font-semibold">{errorText}</p>
      <p className="text-sm text-muted">{FESTIVAL_TEXT.loadErrorHint}</p>
      <button
        type="button"
        onClick={onRetry}
        className="rounded-pill bg-primary px-4 py-2 text-sm font-semibold text-white hover:bg-primary-dark"
      >
        다시 불러오기
      </button>
    </div>
  );
}
