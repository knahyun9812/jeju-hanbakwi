"use client";

// 방문 후기 상태: 감정 · 태그 목록, 이곳의 후기 목록, 로그인, 다녀온 곳인지, 보내는 중, 실패 안내.
// 서버는 lib/api.ts, 계산은 lib/reviews.ts. 서버가 꺼져 있어도 후기 칸만 오류 안내를 그리고 상세 화면은 그대로입니다.
import { useCallback, useEffect, useRef, useState } from "react";
import {
  createReview,
  deleteReview,
  fetchReviewOptions,
  fetchReviews,
  reportReview,
  UnauthorizedError,
  updateReview,
  type ReviewInput,
  type ReviewKind,
  type ReviewList,
  type ReviewOptions,
} from "@/lib/api";
import { mineFirst, reviewFailure, reviewMode, type ReviewFailure } from "@/lib/reviews";
import { useLogin } from "./useLogin";
import { useVisited } from "./useVisited";

export type ReviewsStatus = "loading" | "ready" | "error";
/** 마지막으로 한 일의 결과 한 줄(보냈어요 · 실패 까닭) */
export type ReviewNotice = { ok: "saved" | "updated" | "deleted" | "reported" | "hidden" } | { failure: ReviewFailure };

export function useReviews(kind: ReviewKind, placeId: string) {
  const login = useLogin();
  const { visits } = useVisited();
  const [options, setOptions] = useState<ReviewOptions | null>(null);
  const [list, setList] = useState<ReviewList | null>(null);
  const [status, setStatus] = useState<ReviewsStatus>("loading");
  const [reloadKey, setReloadKey] = useState(0);
  const [sending, setSending] = useState(false);
  const [notice, setNotice] = useState<ReviewNotice | null>(null);
  // 서버가 401 을 준 토큰. 같은 토큰이면 로그인 전처럼 보고 다시 로그인을 안내합니다(useHelpAi 와 같은 방식).
  const [staleToken, setStaleToken] = useState<string | null>(null);
  // 버튼이 잠기기 전에 두 번 눌러도 한 번만 보내게
  const sendingRef = useRef(false);

  const token = login.token && login.token !== staleToken ? login.token : null;

  // 로그인 확인이 끝난 뒤 한 번에 불러옵니다(토큰이 있어야 내 글 표시 mine 이 채워짐).
  useEffect(() => {
    if (login.checking) return;
    const controller = new AbortController();
    Promise.all([fetchReviewOptions(controller.signal), fetchReviews(kind, placeId, token, controller.signal)])
      .then(([nextOptions, nextList]) => {
        setOptions(nextOptions);
        setList(nextList);
        setStatus("ready");
      })
      .catch(() => {
        if (!controller.signal.aborted) setStatus("error");
      });
    return () => controller.abort();
  }, [kind, placeId, token, login.checking, reloadKey]);

  const retry = useCallback(() => {
    setStatus("loading");
    setReloadKey((n) => n + 1);
  }, []);

  /** 보내기 공통: 성공하면 목록을 다시 받고, 실패하면 까닭을 남깁니다. 성공 여부를 돌려줘 입력칸을 비울지 정합니다. */
  const run = useCallback(
    async (job: (token: string) => Promise<ReviewNotice>, action: "write" | "report" = "write"): Promise<boolean> => {
      if (!token || sendingRef.current) return false;
      sendingRef.current = true;
      setSending(true);
      setNotice(null);
      try {
        setNotice(await job(token));
        setReloadKey((n) => n + 1);
        return true;
      } catch (error) {
        if (error instanceof UnauthorizedError) setStaleToken(token);
        setNotice({ failure: reviewFailure(error, action) });
        return false;
      } finally {
        sendingRef.current = false;
        setSending(false);
      }
    },
    [token],
  );

  const items = list ? mineFirst(list.items) : [];
  const mine = items.find((r) => r.mine) ?? null;

  const save = useCallback(
    (input: ReviewInput) =>
      run(async (t) => {
        if (!mine) {
          await createReview(kind, placeId, input, t);
          return { ok: "saved" };
        }
        await updateReview(mine.id, input, t);
        return { ok: "updated" };
      }),
    [run, mine, kind, placeId],
  );

  const remove = useCallback(
    (id: number) =>
      run(async (t) => {
        await deleteReview(id, t);
        return { ok: "deleted" };
      }),
    [run],
  );

  const report = useCallback(
    (id: number) =>
      run(async (t) => {
        const result = await reportReview(id, t);
        return { ok: result.hidden ? "hidden" : "reported" };
      }, "report"),
    [run],
  );

  const mode = reviewMode({
    configured: login.configured,
    checking: login.checking,
    token,
    visited: visits.some((v) => v.id === placeId),
    hasMine: Boolean(mine),
  });

  return { status, retry, options, list, items, mine, mode, token, sending, notice, save, remove, report, signIn: login.signIn };
}
