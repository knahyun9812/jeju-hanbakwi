"use client";

// 관리자 화면 조립: 로그인 → 관리자 확인(서버) → 사용자 · 문화생활 · 특별한 제주 · 후기 · AI 에게 시키기 탭.
// 화면의 안내는 편의일 뿐이고, 진짜로 막는 일은 서버가 합니다(관리자가 아니면 /admin 주소가 403).
// 상태는 hooks/useAdminAccess.ts · useAdminList.ts, 줄 · 입력 칸은 components/admin/ 에 있습니다.
import { useState } from "react";
import { AdminAiPanel } from "@/components/admin/AdminAiPanel";
import { AdminListView, type HiddenFilter } from "@/components/admin/AdminListView";
import { PlaceRow, ReviewRow, UserRow } from "@/components/admin/AdminRows";
import { PlaceForm } from "@/components/admin/PlaceForm";
import { chip } from "@/components/ui";
import { useAdminAccess } from "@/hooks/useAdminAccess";
import { useAdminList } from "@/hooks/useAdminList";
import { useLogin } from "@/hooks/useLogin";
import type { AdminFestival, AdminLocalPlace, AdminReview, AdminUser } from "@/lib/api";
import type { PlaceResource } from "@/lib/admin";
import { ADMIN_TEXT } from "@/lib/brand";

const t = ADMIN_TEXT;
type Tab = keyof typeof ADMIN_TEXT.tabs;
const TABS = Object.keys(t.tabs) as Tab[];

export default function AdminPage() {
  const login = useLogin();
  const access = useAdminAccess(login.token);

  let gate: React.ReactNode = null;
  if (!login.configured) gate = <Notice text={t.noLoginSetup} />;
  else if (login.checking || access.status === "checking") gate = <Notice text={t.checking} status />;
  else if (access.status === "login")
    gate = (
      <Notice text={login.token ? t.sessionExpired : t.needLogin}>
        <button type="button" onClick={login.signIn} className="rounded-pill bg-primary px-5 py-2 text-sm font-semibold text-white hover:bg-primary-dark">
          {t.login}
        </button>
      </Notice>
    );
  else if (access.status === "forbidden") gate = <Notice text={t.forbidden} />;
  else if (access.status === "error")
    gate = (
      <Notice text={access.message}>
        <button type="button" onClick={access.retry} className="rounded-pill bg-primary px-5 py-2 text-sm font-semibold text-white hover:bg-primary-dark">
          {t.retry}
        </button>
      </Notice>
    );

  return (
    <div className="space-y-5">
      <h1 className="text-2xl font-extrabold">{t.title}</h1>
      {gate ?? <AdminTabs token={login.token as string} myEmail={access.email} />}
    </div>
  );
}

function Notice({ text, status, children }: { text: string; status?: boolean; children?: React.ReactNode }) {
  return (
    <div role={status ? "status" : undefined} className="space-y-4 rounded-card border border-line bg-surface p-8 text-center">
      <p className="text-muted">{text}</p>
      {children}
    </div>
  );
}

function AdminTabs({ token, myEmail }: { token: string; myEmail: string | null }) {
  const [tab, setTab] = useState<Tab>("users");
  return (
    <>
      {/* 탭은 휴대폰 폭에서 줄을 넘기지 않고 옆으로 밀어 봅니다 */}
      <div className="-mx-4 flex gap-2 overflow-x-auto px-4 pb-1" role="tablist" aria-label="관리자 보기">
        {TABS.map((key) => (
          <button key={key} type="button" role="tab" aria-selected={tab === key} onClick={() => setTab(key)} className={chip(tab === key)}>
            {t.tabs[key]}
          </button>
        ))}
      </div>
      {/* key 로 탭마다 새로 그려 검색어 · 목록이 섞이지 않게 합니다 */}
      {tab === "users" && <UsersTab key="users" token={token} myEmail={myEmail} />}
      {tab === "festivals" && <PlacesTab key="festivals" resource="festivals" token={token} />}
      {tab === "local" && <PlacesTab key="local" resource="local" token={token} />}
      {tab === "reviews" && <ReviewsTab key="reviews" token={token} />}
      {tab === "ai" && <AdminAiPanel key="ai" token={token} />}
    </>
  );
}

function UsersTab({ token, myEmail }: { token: string; myEmail: string | null }) {
  const [q, setQ] = useState("");
  const list = useAdminList<AdminUser>("users", token, { q });
  const isMe = (user: AdminUser) => !!myEmail && user.email?.toLowerCase() === myEmail.toLowerCase();

  return (
    <AdminListView
      searchPlaceholder={t.searchPlaceholder.users}
      onSearch={setQ}
      {...listProps(list)}
    >
      {list.items.map((user) => (
        <UserRow
          key={user.id}
          user={user}
          isMe={isMe(user)}
          busy={list.busyId === user.id}
          onToggle={() => {
            if (!user.suspended && !window.confirm(t.confirmSuspend(user.email ?? user.id))) return;
            void list.update(user.id, { suspended: !user.suspended });
          }}
        />
      ))}
    </AdminListView>
  );
}

function PlacesTab({ resource, token }: { resource: PlaceResource; token: string }) {
  const [q, setQ] = useState("");
  const [hidden, setHidden] = useState<HiddenFilter>("");
  // 열린 입력 칸: null = 닫힘, "new" = 새로 등록, 그 밖 = 고칠 줄
  const [editing, setEditing] = useState<AdminFestival | AdminLocalPlace | "new" | null>(null);
  const list = useAdminList<AdminFestival | AdminLocalPlace>(resource, token, { q, hidden });

  return (
    <div className="space-y-4">
      {editing && (
        <PlaceForm
          key={editing === "new" ? "new" : editing.id}
          resource={resource}
          original={editing === "new" ? null : editing}
          onSave={(body) => (editing === "new" ? list.create(body) : list.update(editing.id, body))}
          onClose={() => setEditing(null)}
        />
      )}
      <AdminListView
        searchPlaceholder={t.searchPlaceholder[resource]}
        onSearch={setQ}
        hidden={hidden}
        onHidden={setHidden}
        toolbar={
          <button type="button" onClick={() => setEditing("new")} className="rounded-pill bg-primary px-4 py-2 text-sm font-semibold text-white hover:bg-primary-dark">
            + {t.add}
          </button>
        }
        {...listProps(list)}
      >
        {list.items.map((place) => (
          <PlaceRow
            key={place.id}
            place={place}
            busy={list.busyId === place.id}
            onEdit={() => {
              setEditing(place);
              window.scrollTo({ top: 0, behavior: "smooth" });
            }}
            onToggle={() => {
              if (!place.hidden && !window.confirm(t.confirmHide(place.name))) return;
              void list.update(place.id, { hidden: !place.hidden });
            }}
          />
        ))}
      </AdminListView>
    </div>
  );
}

function ReviewsTab({ token }: { token: string }) {
  const [q, setQ] = useState("");
  const [hidden, setHidden] = useState<HiddenFilter>("");
  const list = useAdminList<AdminReview>("reviews", token, { q, hidden });

  return (
    <AdminListView searchPlaceholder={t.searchPlaceholder.reviews} onSearch={setQ} hidden={hidden} onHidden={setHidden} hint={t.reviewHint} {...listProps(list)}>
      {list.items.map((review) => (
        <ReviewRow
          key={review.id}
          review={review}
          busy={list.busyId === review.id}
          onToggle={() => {
            if (!review.hidden && !window.confirm(t.confirmHide(review.body.slice(0, 20)))) return;
            void list.update(review.id, { hidden: !review.hidden });
          }}
        />
      ))}
    </AdminListView>
  );
}

/** 목록 훅의 값 → 목록 틀이 받는 값 (네 탭이 같음) */
function listProps(list: ReturnType<typeof useAdminList>) {
  return {
    status: list.status,
    error: list.error,
    onRetry: list.reload,
    shown: list.items.length,
    total: list.total,
    hasMore: list.hasMore,
    moreBusy: list.moreBusy,
    moreError: list.moreError,
    onMore: list.loadMore,
    actionError: list.actionError,
  };
}
