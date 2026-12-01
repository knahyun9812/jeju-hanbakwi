-- 004_culture_kinds.sql — festivals 테이블에 전시 · 공연을 함께 담기 (내 주제를 "제주 문화생활"로 넓힘)
-- 003 다음에 실행합니다. (여러 번 실행해도 안전)
--
-- 새 테이블을 만들지 않고 kind 칸에 두 값을 더합니다. 전시 · 공연도 축제 · 팝업처럼
-- 이름 · 장소 · 좌표 · 기간이 있어 같은 모양(같은 주소 GET /festivals)으로 보여 줄 수 있기 때문입니다.
--   exhibition: 전시 (시작일 ~ 종료일이 정해져 있고, 끝나면 화면에서 숨김)
--   performance: 공연 (보통 하루. 끝나면 화면에서 숨김)
-- 데이터는 supabase/seed_culture.sql (api/tools/culture_seed.py 로 공공데이터에서 만듦).

alter table public.festivals drop constraint if exists festivals_kind_check;
alter table public.festivals
  add constraint festivals_kind_check check (kind in ('festival', 'popup', 'exhibition', 'performance'));
