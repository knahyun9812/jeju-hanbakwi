-- 003_festivals.sql — 제주 지역축제 · 팝업 테이블 (내 주제)
-- Supabase 대시보드 > SQL Editor 에서 001 · 002 다음에 실행합니다. (여러 번 실행해도 안전)
-- 로컬 도커 DB 는 처음 만들 때 dev/docker-compose.yml 이 자동으로 실행합니다.
--
-- 축제와 팝업을 한 테이블에 둡니다. 차이는 kind 한 칸입니다.
--   festival: 해마다 열리는 축제. start_date ~ end_date 는 "공공데이터에 적힌 올해 개최 기간"입니다.
--   popup:    한 번만 열리는 팝업. start_date ~ end_date 가 곧 열리는 기간이고, 끝나면 화면에서 숨깁니다.
-- "몇 월에 열리는지"는 따로 저장하지 않고 서버가 기간에서 계산합니다(같은 정보를 두 번 적지 않기).

create table if not exists public.festivals (
  id             text primary key,                       -- 주소에 쓰는 이름 (예: canola)
  kind           text not null default 'festival' check (kind in ('festival', 'popup')),
  source         text not null default '공공데이터',      -- 어디서 온 자료인가 (공공데이터 / 직접 입력)
  icon           text not null,                          -- 지도 핀 · 카드 픽토그램 이름 (fish, citrus, store …)
  name           text not null,
  region         text not null check (region in ('제주시', '서귀포시')),
  place          text not null default '',
  lat            double precision not null,
  lng            double precision not null,
  start_date     date not null,
  end_date       date not null check (end_date >= start_date),
  homepage       text,                                   -- 공식 안내 주소 (없으면 null)
  summary        text not null default '',
  highlights     text[] not null default '{}',           -- 즐길 거리 · 먹거리
  tags           text[] not null default '{}',           -- 꽃 · 바다 · 먹거리 · 전통문화 · 특산품 · 공연 (팝업은 서버가 '팝업' 을 붙임)
  image_url      text,                                   -- 카드 사진 (CC0 · 퍼블릭 도메인만)
  image_alt      text,
  image_license  text,
  image_page     text,                                   -- 사진 원본 설명 쪽 주소
  updated_at     timestamptz not null default now()
);

create index if not exists festivals_start_idx on public.festivals (start_date);

-- 보안: 001 과 같습니다. 화면(anon)은 못 읽고, 비밀 키를 가진 우리 서버만 읽습니다.
alter table public.festivals enable row level security;
revoke all on public.festivals from anon, authenticated;
grant  all on public.festivals to service_role;
