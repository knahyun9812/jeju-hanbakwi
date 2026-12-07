-- 012_admin.sql — 관리자 모드: 여행지 숨김 · 사용자 목록과 이용 정지 · 후기 관리 보기
-- 011 다음에 실행합니다. (여러 번 실행해도 안전)
-- 강사 샘플(step-7)의 003_admin.sql 을 이 서비스의 표(festivals · local_places · reviews)에 맞춰 옮겼습니다.

-- 1) 여행지 숨김 ------------------------------------------------------------
-- 지우지 않고 숨깁니다. 후기 · 기기의 찜 · 일정이 그 id 를 가리키고 있어, 지우면 깨지기 때문입니다.
-- 숨긴 곳은 일반 목록 · 상세에 나오지 않고, 관리자 목록에만 나옵니다. 되돌릴 수 있습니다.
alter table public.festivals    add column if not exists hidden boolean not null default false;
alter table public.local_places add column if not exists hidden boolean not null default false;

-- 2) 사용자 목록 · 이용 정지 -------------------------------------------------
-- 로그인 정보(auth.users)는 Supabase 가 관리해 목록으로 넘겨 보기 어렵습니다.
-- 가입할 때마다 한 줄씩 따라 적는 표를 두고, 이용 정지 여부도 여기에 적습니다.
create table if not exists public.profiles (
  no          bigint generated always as identity primary key,   -- 가입 순서 번호
  id          uuid not null unique references auth.users (id) on delete cascade,
  email       text,
  suspended   boolean not null default false,                    -- true 면 후기 쓰기 · 신고 · AI 질문을 못 함
  created_at  timestamptz not null default now()
);

-- 새로 가입하면 profiles 에 한 줄을 자동으로 넣습니다.
-- security definer: 가입을 처리하는 쪽(auth)이 public.profiles 에 쓸 수 있게 함수 주인의 권한으로 실행합니다.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, email)
  values (new.id, new.email)
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- 이 파일을 실행하기 전에 이미 가입한 사람도 넣어 줍니다.
insert into public.profiles (id, email)
select u.id, u.email from auth.users u
on conflict (id) do nothing;

-- 3) 관리자 화면용 보기(view) -------------------------------------------------
-- 사람마다 · 후기마다 따로 세면 줄 수만큼 DB 에 묻게 되므로, 한 번에 세어 주는 보기를 둡니다.
-- security_invoker: 보기를 부른 쪽의 권한으로 아래 표들을 읽습니다(공개 키로는 읽히지 않게).
create or replace view public.admin_users
with (security_invoker = true) as
select
  p.no,
  p.id,
  p.email,
  p.suspended,
  p.created_at,
  (select count(*) from public.reviews r where r.user_id = p.id) as review_count
from public.profiles p;

-- 후기 + 신고 수 + 곳 이름 + 쓴 사람 이메일. 관리자 목록은 신고 많은 순으로 봅니다.
create or replace view public.admin_reviews
with (security_invoker = true) as
select
  r.id,
  r.kind,
  r.place_id,
  coalesce(f.name, l.name, r.place_id) as place_name,
  r.body,
  r.emotion,
  r.tags,
  r.author,
  p.email as user_email,
  r.hidden,
  (select count(*) from public.review_reports rr where rr.review_id = r.id) as report_count,
  r.created_at
from public.reviews r
left join public.festivals    f on r.kind = 'festival' and f.id = r.place_id
left join public.local_places l on r.kind = 'local'    and l.id = r.place_id
left join public.profiles     p on p.id = r.user_id;

-- 4) 보안 ------------------------------------------------------------------
-- 다른 표와 같은 원칙: 공개 키(anon)로는 읽을 수도 쓸 수도 없고, 우리 서버(service_role)만 접근합니다.
-- 보기(view)는 표와 따로 권한을 가지므로 빠뜨리지 않고 막습니다.
alter table public.profiles enable row level security;

revoke all on public.profiles, public.admin_users, public.admin_reviews from anon, authenticated;
grant  all on public.profiles to service_role;
grant  select on public.admin_users, public.admin_reviews to service_role;
revoke execute on function public.handle_new_user() from public, anon, authenticated;

-- 표 모양이 바뀐 것을 API 쪽에 알립니다. (Supabase 는 스스로 알아채지만, 로컬 Docker 에서는 필요합니다)
notify pgrst, 'reload schema';
