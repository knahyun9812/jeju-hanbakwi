"use client";

// 상세 화면 맨 아래 「방문 후기」 칸: 감정 · 제주어 태그 모아 센 수 → 쓰기 칸(늘 보임, 로그인 · 다녀온 곳은 올릴 때 확인) → 후기 목록.
// 상태는 hooks/useReviews.ts 가 갖고 여기는 그리기만 합니다. 강조색은 상세 화면의 --accent(분야 · 칸 색)를 따릅니다.
// id="reviews" 는 나만의 리스트 「후기 쓰기」 버튼이 이 칸으로 바로 내려오게 하려고 둡니다.
import { useEffect, useState, type FormEvent } from "react";
import Link from "next/link";
import { Flag, LogIn, MessageCircle, Pencil, Trash2 } from "lucide-react";
import { ConsentDialog } from "./ConsentDialog";
import { useConsent } from "@/hooks/useConsent";
import { useReviews } from "@/hooks/useReviews";
import { LoadMore } from "./LoadMore";
import type { Review, ReviewKind, ReviewOptions } from "@/lib/api";
import { REVIEW_TEXT as T } from "@/lib/brand";
import { bodyProblem, emotionSummary, reviewDate, tagSummary, toggleEmotion, toggleTag, type SubmitBlock } from "@/lib/reviews";

const smallBtn = "inline-flex items-center gap-1 rounded-pill border border-line px-2.5 py-1 text-xs font-bold text-muted hover:text-ink disabled:opacity-40";

export function ReviewSection({ kind, placeId }: { kind: ReviewKind; placeId: string }) {
  const r = useReviews(kind, placeId);
  const [editing, setEditing] = useState(false);

  // 「후기 쓰기」(/my)로 왔을 때: 상세를 다 불러온 뒤에야 이 칸이 생겨 브라우저가 #reviews 로 내려가지 못하므로 직접 내려 줍니다.
  const ready = r.status !== "loading";
  useEffect(() => {
    if (ready && window.location.hash === "#reviews") document.getElementById("reviews")?.scrollIntoView();
  }, [ready]);

  return (
    <section id="reviews" aria-label={T.heading} className="scroll-mt-20 space-y-3">
      <h2 className="flex items-center gap-2 border-l-4 border-(--accent) pl-2 font-bold">
        <MessageCircle size={18} className="text-(--accent)" aria-hidden="true" />
        {T.heading}
        {r.list && <span className="text-sm font-medium text-muted">{T.count(r.list.total)}</span>}
      </h2>
      <p className="text-xs text-muted">{T.note}</p>

      {r.list && r.options && <Summary options={r.options} emotions={r.list.emotions} tags={r.list.tags} />}
      {r.notice && (
        <p role="status" className={`text-sm font-bold ${"failure" in r.notice ? "text-primary-dark" : "text-(--accent)"}`}>
          {"failure" in r.notice ? T.errors[r.notice.failure] : T.ok[r.notice.ok]}
        </p>
      )}
      {/* 쓰기 칸은 로그인 · 목록 상태와 상관없이 늘 보입니다. 막는 까닭은 「올리기」를 누를 때 알립니다. */}
      {r.options && <WriteArea r={r} options={r.options} editing={editing} setEditing={setEditing} />}

      {r.status === "loading" ? (
        <p role="status" className="rounded-card border border-line bg-surface p-5 text-center text-sm text-muted">
          {T.loading}
        </p>
      ) : r.status === "error" || !r.list ? (
        // 진짜 오류(503 · 서버 꺼짐)만 여기로 옵니다. 후기 0개는 서버가 빈 목록(200)을 주므로 아래 「아직 없어요」.
        <div role="alert" className="space-y-2 rounded-card border border-dashed border-line bg-surface p-5 text-center">
          <p className="text-sm font-semibold">{T.loadError}</p>
          <button type="button" onClick={r.retry} className="rounded-pill bg-primary px-4 py-1.5 text-sm font-bold text-white hover:bg-primary-dark">
            {T.retry}
          </button>
        </div>
      ) : r.items.length === 0 ? (
        <p className="rounded-card border border-dashed border-line bg-surface p-5 text-center text-sm text-muted">{T.empty}</p>
      ) : (
        <ul className="space-y-2">
          {r.items.map((review) => (
            <ReviewItem key={review.id} review={review} options={r.options} r={r} onEdit={() => setEditing(true)} />
          ))}
        </ul>
      )}
      {r.status === "ready" && r.list && (
        <LoadMore hasMore={r.hasMore} more={r.more} onMore={r.loadMore} shown={r.items.length} total={r.list.total} />
      )}
    </section>
  );
}

type Reviews = ReturnType<typeof useReviews>;

/** 감정 · 제주어 태그를 모아 센 수. 후기가 없으면 그리지 않습니다. */
function Summary({ options, emotions, tags }: { options: ReviewOptions; emotions: Record<string, number>; tags: Record<string, number> }) {
  const e = emotionSummary(emotions, options.emotions);
  const t = tagSummary(tags);
  if (e.length === 0 && t.length === 0) return null;
  return (
    <div className="flex flex-wrap gap-1.5">
      {e.map((x) => (
        <span key={x.key} className="rounded-pill border border-line bg-surface px-2.5 py-1 text-xs font-bold">
          <span aria-hidden="true">{x.emoji}</span> {x.label} {x.count}
        </span>
      ))}
      {t.map(([word, n]) => (
        <span key={word} className="rounded-pill bg-sky px-2.5 py-1 text-xs font-bold text-secondary">
          #{word} {n}
        </span>
      ))}
    </div>
  );
}

/** 쓰기 자리: 새로 쓰기, 또는 내 글이 있으면 목록의 「고치기」를 눌렀을 때만 고치기 */
function WriteArea({ r, options, editing, setEditing }: { r: Reviews; options: ReviewOptions; editing: boolean; setEditing: (v: boolean) => void }) {
  if (r.mine) {
    if (!editing) return null;
    return <ReviewForm key={r.mine.id} r={r} options={options} initial={r.mine} onDone={() => setEditing(false)} />;
  }
  return <ReviewForm key="new" r={r} options={options} initial={null} onDone={() => {}} />;
}

/** 「올리기」를 눌렀는데 막혔을 때 쓰기 칸 아래에 띄우는 알림 */
function BlockNotice({ block, onLogin }: { block: SubmitBlock; onLogin: () => void }) {
  if (block === "off") return <p role="alert" className="text-sm font-bold text-primary-dark">{T.loginOff}</p>;
  if (block === "checking") return <p role="status" className="text-sm text-muted">{T.checking}</p>;
  if (block === "login") {
    return (
      <div role="alert" className="space-y-2 rounded-card bg-sand p-3">
        <p className="text-sm font-bold">{T.needLogin}</p>
        <LoginButton signIn={onLogin} />
      </div>
    );
  }
  return (
    <div role="alert" className="space-y-1 rounded-card bg-sand p-3 text-sm">
      <p className="font-bold">{T.notVisited}</p>
      <Link href="/my" className="text-xs font-bold text-secondary underline">
        {T.myListLink} →
      </Link>
    </div>
  );
}

/** 로그인 버튼. 개인정보 수집 · 이용에 아직 동의하지 않았으면 동의 창부터 띄웁니다(도움말 AI 와 같은 방식). */
function LoginButton({ signIn }: { signIn: () => void }) {
  const consent = useConsent();
  const [asking, setAsking] = useState(false);
  if (asking) {
    return (
      <ConsentDialog
        onCancel={() => setAsking(false)}
        onAgree={() => {
          consent.agree();
          signIn();
        }}
      />
    );
  }
  return (
    <div className="space-y-1.5">
      <button
        type="button"
        onClick={() => (consent.agreed ? signIn() : setAsking(true))}
        className="flex w-full items-center justify-center gap-2 rounded-pill bg-primary px-4 py-2 text-sm font-bold text-white hover:bg-primary-dark sm:w-auto"
      >
        <LogIn size={16} aria-hidden="true" />
        {T.login}
      </button>
      <p className="text-xs text-muted">{T.loginWhy}</p>
    </div>
  );
}

function ReviewForm({ r, options, initial, onDone }: { r: Reviews; options: ReviewOptions; initial: Review | null; onDone: () => void }) {
  // 새로 쓰는 칸은 로그인하러 다녀오기 전에 맡겨 둔 글이 있으면 그것으로 시작합니다.
  const [start] = useState(() => initial ?? r.readDraft());
  const [body, setBody] = useState(start?.body ?? "");
  const [emotion, setEmotion] = useState<string | null>(start?.emotion ?? null);
  const [tags, setTags] = useState<string[]>(start?.tags ?? []);
  const [block, setBlock] = useState<SubmitBlock | null>(null);
  const problem = bodyProblem(body, options.max_length);
  const still = block ? r.blockFor(Boolean(initial)) : null;

  const onSubmit = async (e: FormEvent) => {
    e.preventDefault();
    if (problem || r.sending) return;
    // 로그인 · 다녀온 곳은 누를 때 확인합니다. 막혀도 쓰던 글은 그대로 둡니다.
    const why = r.blockFor(Boolean(initial));
    setBlock(why);
    if (why) return;
    if (await r.save({ body: body.trim(), emotion, tags })) {
      r.clearDraft();
      setBody("");
      setEmotion(null);
      setTags([]);
      onDone();
    }
  };

  return (
    <form onSubmit={onSubmit} className="space-y-3 rounded-card border border-line bg-surface p-4">
      <p className="text-sm font-bold">{initial ? T.editTitle : T.writeTitle}</p>
      <textarea
        value={body}
        onChange={(e) => setBody(e.target.value)}
        placeholder={T.placeholder}
        aria-label={T.placeholder}
        rows={3}
        className="w-full resize-y rounded-card border border-line bg-surface px-3 py-2 text-sm focus:border-(--accent) focus:outline-none"
      />
      <p className={`text-right text-xs ${problem === "long" ? "font-bold text-primary-dark" : "text-muted"}`}>
        {problem === "long" ? T.tooLong(options.max_length) : `${body.trim().length}/${options.max_length}`}
      </p>

      <fieldset className="space-y-1.5">
        <legend className="text-xs font-bold text-muted">{T.emotionLabel}</legend>
        <div className="flex flex-wrap gap-1.5">
          {options.emotions.map((x) => (
            <button
              key={x.key}
              type="button"
              aria-pressed={emotion === x.key}
              onClick={() => setEmotion(toggleEmotion(emotion, x.key))}
              className={`rounded-pill border px-2.5 py-1 text-xs font-bold ${emotion === x.key ? "border-(--accent) bg-(--accent) text-white" : "border-line bg-surface"}`}
            >
              <span aria-hidden="true">{x.emoji}</span> {x.label}
            </button>
          ))}
        </div>
      </fieldset>

      <fieldset className="space-y-1.5">
        <legend className="text-xs font-bold text-muted">{T.tagLabel(options.max_tags)}</legend>
        <div className="flex flex-wrap gap-1.5">
          {options.tags.map((x) => {
            const on = tags.includes(x.word);
            return (
              <button
                key={x.word}
                type="button"
                aria-pressed={on}
                title={x.meaning}
                disabled={!on && tags.length >= options.max_tags}
                onClick={() => setTags((current) => toggleTag(current, x.word, options.max_tags))}
                className={`rounded-pill px-2.5 py-1 text-xs font-bold disabled:opacity-40 ${on ? "bg-secondary text-white" : "bg-sky text-secondary"}`}
              >
                #{x.word}
                <span className="ml-1 font-medium opacity-80">{x.meaning}</span>
              </button>
            );
          })}
        </div>
      </fieldset>

      <div className="flex gap-2">
        {initial && (
          <button type="button" onClick={onDone} className="flex-1 rounded-pill border border-line px-3 py-2 text-sm font-bold text-muted">
            {T.cancel}
          </button>
        )}
        <button
          type="submit"
          disabled={Boolean(problem) || r.sending}
          className="flex-[2] rounded-pill bg-(--accent) px-3 py-2 text-sm font-bold text-white hover:opacity-90 disabled:opacity-40"
        >
          {initial ? T.update : T.submit}
        </button>
      </div>
      {/* 로그인하고 돌아오면 까닭이 풀리므로, 지금도 막혀 있을 때만 보입니다. */}
      {still && (
        <BlockNotice
          block={still}
          onLogin={() => {
            r.keepDraft({ body, emotion, tags });
            r.signIn();
          }}
        />
      )}
    </form>
  );
}

function ReviewItem({ review, options, r, onEdit }: { review: Review; options: ReviewOptions | null; r: Reviews; onEdit: () => void }) {
  const emotion = options?.emotions.find((e) => e.key === review.emotion);
  const remove = () => {
    if (window.confirm(T.removeConfirm)) void r.remove(review.id);
  };
  const report = () => {
    if (window.confirm(T.reportConfirm)) void r.report(review.id);
  };
  return (
    <li className={`space-y-1.5 rounded-card border p-3 text-sm ${review.mine ? "border-(--accent) bg-surface" : "border-line bg-surface"}`}>
      <div className="flex items-center justify-between gap-2 text-xs text-muted">
        <span className="min-w-0 truncate">
          {review.mine && <span className="mr-1 font-bold text-(--accent)">{T.mine}</span>}
          {review.author} · {reviewDate(review.created_at)}
          {review.edited && ` · ${T.edited}`}
        </span>
        {/* 고치기 · 지우기 · 신고는 로그인해야 보입니다(토큰 없이는 서버가 401) */}
        {r.token && (
          <span className="flex shrink-0 gap-1.5">
            {review.mine ? (
              <>
                <button type="button" onClick={onEdit} disabled={r.sending} className={smallBtn}>
                  <Pencil size={12} aria-hidden="true" />
                  {T.edit}
                </button>
                <button type="button" onClick={remove} disabled={r.sending} className={smallBtn}>
                  <Trash2 size={12} aria-hidden="true" />
                  {T.remove}
                </button>
              </>
            ) : (
              <button type="button" onClick={report} disabled={r.sending} aria-label={`${review.author} ${T.report}`} className={smallBtn}>
                <Flag size={12} aria-hidden="true" />
                {T.report}
              </button>
            )}
          </span>
        )}
      </div>
      <p className="whitespace-pre-wrap break-words">
        {emotion && (
          <span className="mr-1" role="img" aria-label={emotion.label}>
            {emotion.emoji}
          </span>
        )}
        {review.body}
      </p>
      {review.tags.length > 0 && (
        <ul className="flex flex-wrap gap-1" aria-label="제주어 태그">
          {review.tags.map((tag) => (
            <li key={tag} className="rounded-pill bg-sky px-2 py-0.5 text-[11px] font-bold text-secondary">
              #{tag}
            </li>
          ))}
        </ul>
      )}
    </li>
  );
}
