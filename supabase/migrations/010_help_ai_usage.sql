-- 010_help_ai_usage.sql — 도움말 챗봇 AI 를 서버 키로 하루 몇 번 썼는지 세는 표
-- 009 다음에 실행합니다. (여러 번 실행해도 안전)
--
-- 왜 세나: 서버 키는 우리가 돈을 냅니다. 로그인 사용자마다 하루 3번까지만 무료로 쓰고,
-- 그 뒤로는 사용자 본인 키로 묻게 합니다. 질문 내용은 저장하지 않고 횟수만 둡니다.
-- 사용자가 지워지면(on delete cascade) 횟수도 함께 지워집니다.

create table if not exists public.help_ai_usage (
  user_id  uuid not null references auth.users (id) on delete cascade,
  day      date not null,          -- 한국 날짜
  count    int  not null default 0,
  primary key (user_id, day)
);

-- 보안: 화면(anon · authenticated)은 못 읽고 못 씁니다. 비밀 키를 가진 우리 서버만 셉니다.
-- (화면이 직접 고칠 수 있으면 횟수를 0 으로 되돌릴 수 있으니까요)
alter table public.help_ai_usage enable row level security;
revoke all on public.help_ai_usage from anon, authenticated;
grant  all on public.help_ai_usage to service_role;
