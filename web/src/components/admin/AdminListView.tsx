// 관리자 목록 한 칸의 틀: 검색 줄 · 보기 조건 · 개수 · 불러오는 중 / 결과 없음 / 오류 · 목록 · 더 보기.
// 표 대신 줄마다 카드로 그려 휴대폰 폭에서도 칸이 넘치지 않게 합니다.
"use client";

import { useState, type ReactNode } from "react";
import { ADMIN_TEXT } from "@/lib/brand";
import { chip } from "@/components/ui";
import type { ListStatus } from "@/hooks/useAdminList";

export type HiddenFilter = "" | "true" | "false";

type Props = {
  searchPlaceholder: string;
  onSearch: (q: string) => void;
  /** 숨김 보기 조건(사용자 목록에는 없음) */
  hidden?: HiddenFilter;
  onHidden?: (value: HiddenFilter) => void;
  status: ListStatus;
  error: string;
  onRetry: () => void;
  shown: number;
  total: number;
  hasMore: boolean;
  moreBusy: boolean;
  moreError: string;
  onMore: () => void;
  actionError: string;
  /** 목록 위 버튼(새로 등록 등) */
  toolbar?: ReactNode;
  hint?: string;
  children: ReactNode;
};

const FILTERS: HiddenFilter[] = ["", "false", "true"];

export function AdminListView(props: Props) {
  const [text, setText] = useState("");
  const t = ADMIN_TEXT;

  return (
    <section className="space-y-4">
      <form
        role="search"
        className="flex gap-2"
        onSubmit={(event) => {
          event.preventDefault();
          props.onSearch(text.trim());
        }}
      >
        <input
          type="search"
          value={text}
          onChange={(event) => setText(event.target.value)}
          placeholder={props.searchPlaceholder}
          aria-label={props.searchPlaceholder}
          maxLength={50}
          className="min-w-0 flex-1 rounded-pill border border-line bg-surface px-4 py-2 text-sm"
        />
        <button type="submit" className="shrink-0 rounded-pill bg-primary px-4 py-2 text-sm font-semibold text-white hover:bg-primary-dark">
          {t.search}
        </button>
      </form>

      <div className="flex flex-wrap items-center gap-2">
        {props.onHidden &&
          FILTERS.map((value) => (
            <button key={value || "all"} type="button" aria-pressed={props.hidden === value} onClick={() => props.onHidden?.(value)} className={chip(props.hidden === value)}>
              {t.hiddenFilter[value === "" ? "" : value]}
            </button>
          ))}
        {props.status === "ready" && <span className="text-sm text-muted">{t.total(props.shown, props.total)}</span>}
        {props.toolbar && <div className="ml-auto">{props.toolbar}</div>}
      </div>

      {props.hint && <p className="text-sm text-muted">{props.hint}</p>}

      {props.actionError && (
        <p role="alert" className="rounded-card border border-primary bg-surface p-3 text-sm text-primary">
          {props.actionError}
        </p>
      )}

      {props.status === "loading" ? (
        <p role="status" className="rounded-card border border-line bg-surface p-8 text-center text-sm text-muted">
          {t.loading}
        </p>
      ) : props.status === "error" ? (
        <div role="alert" className="space-y-3 rounded-card border border-dashed border-line bg-surface p-8 text-center">
          <p className="font-semibold">{props.error}</p>
          <button type="button" onClick={props.onRetry} className="rounded-pill bg-primary px-4 py-2 text-sm font-semibold text-white hover:bg-primary-dark">
            {t.retry}
          </button>
        </div>
      ) : props.total === 0 ? (
        <div className="rounded-card border border-dashed border-line bg-surface p-8 text-center">
          <p className="font-semibold">{t.empty}</p>
          <p className="mt-1 text-sm text-muted">{t.emptyHint}</p>
        </div>
      ) : (
        <>
          <ul className="space-y-2">{props.children}</ul>
          {props.moreError && (
            <p role="alert" className="text-center text-sm text-primary">
              {props.moreError}
            </p>
          )}
          {props.hasMore && (
            <div className="text-center">
              <button
                type="button"
                onClick={props.onMore}
                disabled={props.moreBusy}
                className="rounded-pill border border-line bg-surface px-6 py-2 text-sm font-semibold hover:border-primary disabled:opacity-60"
              >
                {props.moreBusy ? t.moreLoading : t.more}
              </button>
            </div>
          )}
        </>
      )}
    </section>
  );
}
