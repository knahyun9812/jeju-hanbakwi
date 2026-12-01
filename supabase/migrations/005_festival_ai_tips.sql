-- 005_festival_ai_tips.sql — 문화생활 상세 화면의 "AI 꿀팁"을 한 번 만들면 저장해 두는 표
-- 004 다음에 실행합니다. (여러 번 실행해도 안전)
--
-- 왜 저장하나: AI(Gemini)를 부를 때마다 몇 초가 걸리고 사용량이 줄어듭니다.
-- 행사마다 한 번만 만들어 두고, 다음부터는 저장한 것을 돌려줍니다.
-- 행사가 지워지면(on delete cascade) 꿀팁도 함께 지워집니다.

create table if not exists public.festival_ai_tips (
  festival_id  text primary key references public.festivals (id) on delete cascade,
  tips         text[] not null,
  model        text not null default '',
  created_at   timestamptz not null default now()
);

-- 보안: 003 과 같습니다. 화면(anon)은 못 읽고, 비밀 키를 가진 우리 서버만 읽고 씁니다.
alter table public.festival_ai_tips enable row level security;
revoke all on public.festival_ai_tips from anon, authenticated;
grant  all on public.festival_ai_tips to service_role;
