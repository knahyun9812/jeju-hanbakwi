// 관리자 목록의 한 줄(카드): 사용자 · 여행지 · 후기. 단추를 누르면 확인 창을 띄운 뒤 부모가 준 함수를 부릅니다.
// 줄 안의 글은 줄바꿈되고(break-words), 단추는 아래로 내려가 휴대폰 폭에서도 넘치지 않습니다.
import type { AdminFestival, AdminLocalPlace, AdminReview, AdminUser } from "@/lib/api";
import { KIND_NAMES, shortDate } from "@/lib/admin";
import { ADMIN_TEXT, SPECIAL_TEXT } from "@/lib/brand";

const t = ADMIN_TEXT;
const rowClass = "flex flex-col gap-3 rounded-card border border-line bg-surface p-4 sm:flex-row sm:items-center sm:justify-between";
const actionClass = "rounded-pill border border-line px-3 py-1.5 text-sm font-semibold hover:border-primary disabled:opacity-50";

function Badge({ children, strong }: { children: React.ReactNode; strong?: boolean }) {
  return (
    <span className={`inline-block rounded-pill px-2 py-0.5 text-xs font-semibold ${strong ? "bg-primary text-white" : "border border-line text-muted"}`}>{children}</span>
  );
}

export function UserRow({ user, isMe, busy, onToggle }: { user: AdminUser; isMe: boolean; busy: boolean; onToggle: () => void }) {
  return (
    <li className={rowClass}>
      <div className="min-w-0 space-y-1">
        <p className="break-all font-semibold">
          {user.email ?? "(이메일 없음)"} {isMe && <Badge>{t.meBadge}</Badge>} {user.suspended && <Badge strong>{t.suspendedBadge}</Badge>}
        </p>
        <p className="text-sm text-muted">
          {t.joined} {shortDate(user.created_at)} · {t.reviewCount(user.review_count)}
        </p>
      </div>
      {/* 자기 자신은 정지 단추를 잠급니다(서버도 400 으로 막음) */}
      <button type="button" className={`${actionClass} shrink-0 self-start sm:self-auto`} disabled={busy || (isMe && !user.suspended)} onClick={onToggle}>
        {user.suspended ? t.release : t.suspend}
      </button>
    </li>
  );
}

export function PlaceRow({ place, busy, onEdit, onToggle }: { place: AdminFestival | AdminLocalPlace; busy: boolean; onEdit: () => void; onToggle: () => void }) {
  const type = "kind" in place ? KIND_NAMES[place.kind] ?? place.kind : SPECIAL_TEXT.sections[place.section as keyof typeof SPECIAL_TEXT.sections] ?? place.section;
  const period = "kind" in place && place.start_date ? `${place.start_date} ~ ${place.end_date ?? ""}` : null;
  return (
    <li className={`${rowClass} ${place.hidden ? "opacity-70" : ""}`}>
      <div className="min-w-0 space-y-1">
        <p className="break-words font-semibold">
          {place.name} {place.hidden && <Badge strong>{t.hiddenBadge}</Badge>}
        </p>
        <p className="break-words text-sm text-muted">
          {type} · {place.region}
          {period && ` · ${period}`} · {place.source}
        </p>
      </div>
      <div className="flex shrink-0 gap-2">
        <button type="button" className={actionClass} disabled={busy} onClick={onEdit}>
          {t.edit}
        </button>
        <button type="button" className={actionClass} disabled={busy} onClick={onToggle}>
          {place.hidden ? t.unhide : t.hide}
        </button>
      </div>
    </li>
  );
}

export function ReviewRow({ review, busy, onToggle }: { review: AdminReview; busy: boolean; onToggle: () => void }) {
  return (
    <li className={`${rowClass} ${review.hidden ? "opacity-70" : ""}`}>
      <div className="min-w-0 space-y-1">
        <p className="text-sm text-muted">
          {review.report_count > 0 && <Badge strong>{t.reportCount(review.report_count)}</Badge>} {review.hidden && <Badge>{t.hiddenBadge}</Badge>}{" "}
          <span className="break-words">{review.place_name}</span>
        </p>
        <p className="whitespace-pre-wrap break-words">{review.body}</p>
        <p className="break-all text-xs text-muted">
          {review.user_email ?? review.author} · {shortDate(review.created_at)}
        </p>
      </div>
      <button type="button" className={`${actionClass} shrink-0 self-start sm:self-auto`} disabled={busy} onClick={onToggle}>
        {review.hidden ? t.unhide : t.hide}
      </button>
    </li>
  );
}
