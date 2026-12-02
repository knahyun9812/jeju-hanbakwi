-- 007_sport_kind.sql — 분야에 「스포츠」(sport) 더하기
-- 006 다음에 실행합니다. (여러 번 실행해도 안전)
--
-- sport: 걷기대회 · 수영대회 · 도민체육대회처럼 해마다 열리는 스포츠 행사.
--   축제처럼 start_date ~ end_date 는 "공공데이터에 적힌 올해 개최 기간"이고, 화면은 그 날짜를 다음 해로 옮겨 예상합니다.
--   화면은 가까운(약 2달 안) 스포츠 행사만 보여 줍니다(너무 먼 일정은 숨김).
-- 데이터는 supabase/seed_sports.sql. 서귀포 겨울바다 국제펭귄 수영대회는 축제에서 스포츠로 옮깁니다.

alter table public.festivals drop constraint if exists festivals_kind_check;
alter table public.festivals
  add constraint festivals_kind_check check (kind in ('festival', 'popup', 'exhibition', 'performance', 'sport'));
