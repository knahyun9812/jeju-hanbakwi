// 상세 화면의 꿀팁 두 상자: ① 공식 데이터로 정리한 꿀팁 ② AI 꿀팁(참고용, 후기 아님).
// 두 상자의 생김새를 다르게 해서, 사실(데이터)과 AI 의 말을 헷갈리지 않게 합니다.
import { Lightbulb, Sparkles } from "lucide-react";
import type { AiStatus } from "@/hooks/useFestivalDetail";
import type { AiTips } from "@/lib/api";
import { DETAIL_TEXT } from "@/lib/brand";

export function DataTips({ tips }: { tips: string[] }) {
  if (tips.length === 0) return null;
  return (
    <section aria-label={DETAIL_TEXT.tipsHeading} className="space-y-2 rounded-card border border-line bg-surface p-5">
      <h2 className="flex items-center gap-2 font-bold">
        <Lightbulb size={18} className="text-primary" aria-hidden="true" />
        {DETAIL_TEXT.tipsHeading}
      </h2>
      <ul className="list-disc space-y-1 pl-5 text-sm">
        {tips.map((tip) => (
          <li key={tip}>{tip}</li>
        ))}
      </ul>
      <p className="text-xs text-muted">{DETAIL_TEXT.tipsNote}</p>
    </section>
  );
}

export function AiTipsBox({ ai, status }: { ai: AiTips | null; status: AiStatus }) {
  const tips = status === "ready" && ai ? ai.tips : [];
  return (
    <section
      aria-label={DETAIL_TEXT.aiHeading}
      className="space-y-2 rounded-card border border-dashed border-secondary/50 bg-secondary/5 p-5"
    >
      <h2 className="flex items-center gap-2 font-bold">
        <Sparkles size={18} className="text-secondary" aria-hidden="true" />
        {DETAIL_TEXT.aiHeading}
        <span className="rounded-pill bg-secondary/15 px-2 py-0.5 text-[11px] font-semibold text-secondary">AI 참고용</span>
      </h2>
      {status === "loading" ? (
        <p role="status" className="text-sm text-muted">
          {DETAIL_TEXT.aiLoading}
        </p>
      ) : tips.length === 0 ? (
        <p className="text-sm text-muted">{DETAIL_TEXT.aiUnavailable}</p>
      ) : (
        <ul className="list-disc space-y-1 pl-5 text-sm">
          {tips.map((tip) => (
            <li key={tip}>{tip}</li>
          ))}
        </ul>
      )}
      <p className="text-xs text-muted">{DETAIL_TEXT.aiNote}</p>
    </section>
  );
}
