// "더 많은 축제 · 팝업 정보" — 최신 축제 · 행사 · 전시가 올라오는 공식 사이트로 가는 링크 카드.
// 홈(팝업 안내 아래)과 축제 · 팝업 목록 화면 아래에서 함께 씁니다.
import { ExternalLink } from "lucide-react";
import { INFO_SITES } from "@/lib/infoSites";
import { FESTIVAL_TEXT } from "@/lib/brand";

export function InfoSiteLinks() {
  return (
    <section aria-label={FESTIVAL_TEXT.infoHeading} className="space-y-3">
      <div>
        <h3 className="font-bold">{FESTIVAL_TEXT.infoHeading}</h3>
        <p className="text-sm text-muted">{FESTIVAL_TEXT.infoHint}</p>
      </div>
      <ul className="grid gap-3 sm:grid-cols-3">
        {INFO_SITES.map((site) => (
          <li key={site.url}>
            {/* 다른 사이트라서 새 탭으로 엽니다. noopener · noreferrer 는 열린 사이트가 이 화면을 건드리지 못하게 막습니다. */}
            <a
              href={site.url}
              target="_blank"
              rel="noopener noreferrer"
              className="flex h-full flex-col gap-1 rounded-card border border-line bg-surface p-4 hover:border-primary"
            >
              <span className="text-xs font-semibold text-secondary">{site.owner}</span>
              <span className="flex items-center gap-1 font-bold">
                {site.name}
                <ExternalLink size={14} className="text-muted" aria-hidden="true" />
                <span className="sr-only">(새 탭에서 열림)</span>
              </span>
              <span className="text-sm text-muted">{site.summary}</span>
            </a>
          </li>
        ))}
      </ul>
    </section>
  );
}
