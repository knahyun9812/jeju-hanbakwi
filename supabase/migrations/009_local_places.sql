-- 009_local_places.sql — 「특별한 제주」 탭: 오일장 · 오름 · 해수욕장 · 올레길 · 향토음식 · 신화와 박물관
-- 008 다음에 실행합니다. (여러 번 실행해도 안전)
--
-- festivals 와 따로 둔 까닭: 여기는 기간이 없는 "장소"이고, 칸마다 필요한 값(장날 · 코스 거리 · 오름 높이 …)이 달라서
--   festivals 의 칸(start_date · months …)과 맞지 않습니다.
-- 칸마다 다른 값은 extra(jsonb) 한 칸에 두고, 화면 모양(docs/api.md 의 LocalPlace)은 서버가 services/local_places.py 에서 만듭니다.
-- 데이터는 supabase/seed_local.sql (api/tools/local_seed.py 가 키 없는 공공데이터에서 만듦).

create table if not exists public.local_places (
  id          text primary key,                      -- 주소에 쓰는 이름 (예: market-jeju-city, olle-1)
  section     text not null check (section in ('market', 'oreum', 'beach', 'olle', 'food', 'myth')),
  sort_key    integer not null default 0,            -- 칸 안 순서 (올레 코스 번호 순 등). 같으면 이름 순
  icon        text not null,
  name        text not null,
  region      text not null check (region in ('제주시', '서귀포시')),
  address     text not null default '',
  lat         double precision not null,
  lng         double precision not null,
  summary     text not null default '',
  tags        text[] not null default '{}',
  homepage    text,
  source      text not null default '공공데이터',
  extra       jsonb not null default '{}'::jsonb,    -- 칸마다 다른 값 (장날 끝자리 · 코스 · 오름 · 해수욕장 · 메뉴 · 상세 표)
  updated_at  timestamptz not null default now()
);

create index if not exists local_places_section_idx on public.local_places (section, sort_key, name);

-- 보안: 다른 표와 같습니다. 화면(anon)은 못 읽고, 비밀 키를 가진 우리 서버만 읽습니다.
alter table public.local_places enable row level security;
revoke all on public.local_places from anon, authenticated;
grant  all on public.local_places to service_role;
