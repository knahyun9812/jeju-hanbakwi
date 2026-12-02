-- 008_space_kind.sql — 분야에 「문화공간」(space) 더하기: 서점 · 도서관 · 복합문화공간처럼 늘 열려 있는 곳
-- 007 다음에 실행합니다. (여러 번 실행해도 안전)
--
-- space: 행사가 아니라 "장소"라서 열리는 기간이 없습니다. 그래서 space 만 start_date · end_date 를 비워 둘 수 있게 합니다.
--   다른 분야(축제 · 팝업 · 전시 · 공연 · 스포츠)는 지금처럼 두 날짜가 꼭 있어야 합니다.
--   화면은 space 를 "상시 운영"으로 보여 주고, 끝남 · 달 거르기에서 늘 열린 곳으로 셉니다.
-- 데이터는 supabase/seed_spaces.sql (api/tools/space_seed.py 가 키 없는 공공데이터 — 전국도서관표준데이터 ·
--   전국 아동서점 상세운영정보 · 제주놀다 행사 장소 — 에서 만듦).

alter table public.festivals drop constraint if exists festivals_kind_check;
alter table public.festivals
  add constraint festivals_kind_check check (kind in ('festival', 'popup', 'exhibition', 'performance', 'sport', 'space'));

alter table public.festivals alter column start_date drop not null;
alter table public.festivals alter column end_date drop not null;

-- 날짜가 없어도 되는 것은 space 뿐
alter table public.festivals drop constraint if exists festivals_dates_check;
alter table public.festivals
  add constraint festivals_dates_check check (kind = 'space' or (start_date is not null and end_date is not null));
