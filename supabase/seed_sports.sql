-- seed_sports.sql — 제주 스포츠 행사 3곳 (007_sport_kind.sql 다음에 실행. 같은 id 는 덮어써서 여러 번 실행해도 안전)
-- 출처: 공공데이터포털 "전국문화축제표준데이터"(15013104, 이용허락범위 제한 없음)에서 제주 42건 중 스포츠 대회 3건.
--   이름 · 장소 · 기간 · 좌표 · 홈페이지는 원본 그대로, summary 는 원본 "축제내용"을 다듬은 것입니다.
--   (마라톤 · 프로축구 일정은 공공데이터에 제주 자료가 없어 넣지 못했습니다)
-- 펭귄 수영대회는 seed_festivals.sql 에서 축제로 넣던 것을 스포츠로 옮깁니다(사진 등 나머지 칸은 그대로).

insert into public.festivals
  (id, kind, source, icon, name, region, place, lat, lng, start_date, end_date, homepage, summary, highlights, tags, indoor)
values
  ('jeju-sports-festival', 'sport', '공공데이터', 'trophy', '제주특별자치도민체육대회', '서귀포시', '공천포전지훈련센터 주경기장', 33.27680424, 126.6409078, '2026-05-08', '2026-05-10', 'https://jejusportsf.kr/introduction/summary/summary.htm', '제주 도민이 종목별로 겨루는 체육대회. 개막식 · 성화봉송 · 폐회식이 열려요.', array['개막식','성화봉송','종목별 경기']::text[], '{}'::text[], false),
  ('canola-walk', 'sport', '공공데이터', 'trophy', '서귀포 유채꽃 국제걷기대회', '서귀포시', '제주월드컵경기장 및 서귀포시 일원', 33.24621937, 126.5092753, '2026-03-28', '2026-03-29', 'https://jejusta.or.kr/pages.php?p=3_1_1_1', '유채꽃 피는 서귀포를 코스별로 걷는 대회. 홍보 · 체험 부스도 열려요.', array['코스별 걷기','체험 부스']::text[], '{}'::text[], false)
on conflict (id) do update set
  kind = excluded.kind, icon = excluded.icon, name = excluded.name, region = excluded.region, place = excluded.place,
  lat = excluded.lat, lng = excluded.lng, start_date = excluded.start_date, end_date = excluded.end_date,
  homepage = excluded.homepage, summary = excluded.summary, highlights = excluded.highlights,
  indoor = excluded.indoor, updated_at = now();

update public.festivals set kind = 'sport' where id = 'penguin-swim';
