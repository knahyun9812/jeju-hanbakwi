-- 011_reviews.sql — 방문 후기: 짧은 글 + 감정 이모지 하나 + 제주어 태그 여러 개 (별점 없음)
-- 010 다음에 실행합니다. (여러 번 실행해도 안전)
--
-- 감정 · 태그를 따로 표로 두지 않고 후기 한 줄에 함께 둔 까닭: 둘 다 "글에 붙는 것"이라
--   글과 함께 쓰고 지우면 되고, 목록(어떤 이모지 · 어떤 말)은 서버의 api/constants.py 한 곳에서 고칩니다.
--   (목록을 DB 제약으로 묶으면 태그 하나 고칠 때마다 마이그레이션이 필요합니다)
-- 사용자가 지워지면(on delete cascade) 그 사람의 후기 · 신고도 함께 지워집니다.

create table if not exists public.reviews (
  id          bigint generated always as identity primary key,
  user_id     uuid not null references auth.users (id) on delete cascade,
  kind        text not null check (kind in ('festival', 'local')),   -- festivals 또는 local_places
  place_id    text not null,                                         -- festivals.id 또는 local_places.id
  author      text not null default '',                              -- 이메일 앞 두 글자 + ** (이메일 전체는 두지 않음)
  body        text not null check (char_length(body) between 1 and 300),
  emotion     text,                                                  -- 감정 key (없어도 됨)
  tags        text[] not null default '{}',                          -- 제주어 태그
  hidden      boolean not null default false,                        -- 신고가 쌓여 숨김
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  unique (user_id, kind, place_id)                                   -- 한 사람이 한 곳에 하나
);

create index if not exists reviews_place_idx on public.reviews (kind, place_id, created_at desc);

-- 신고: 같은 사람은 한 번만 셉니다(기본 키). 서로 다른 3명이면 서버가 hidden 을 켭니다.
create table if not exists public.review_reports (
  review_id   bigint not null references public.reviews (id) on delete cascade,
  user_id     uuid not null references auth.users (id) on delete cascade,
  created_at  timestamptz not null default now(),
  primary key (review_id, user_id)
);

-- 보안: 화면(anon · authenticated)은 못 읽고 못 씁니다. 비밀 키를 가진 우리 서버만 다룹니다.
-- (화면이 직접 쓸 수 있으면 남의 글을 고치거나 신고 수를 바꿀 수 있으니까요)
-- 서버는 RLS 를 건너뛰므로, 고치기 · 지우기 질의에는 항상 user_id 조건을 붙입니다(api/repo.py).
alter table public.reviews enable row level security;
alter table public.review_reports enable row level security;
revoke all on public.reviews from anon, authenticated;
revoke all on public.review_reports from anon, authenticated;
grant  all on public.reviews to service_role;
grant  all on public.review_reports to service_role;
