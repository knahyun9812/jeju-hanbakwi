-- 006_festival_indoor.sql — 실내 · 야외 구분 (비 오는 날 실내 추천에 씀)
-- 005 다음에 실행합니다. (여러 번 실행해도 안전)
--
-- indoor: true(실내) · false(야외) · null(모름)
--   전시 · 공연: seed_culture.sql 이 넣음 (문예회관 · 돌문화공원 전시실은 실내, 제주놀다는 원본의 실내/야외 표시)
--   축제: 모두 바깥 행사라 아래에서 false 로 정합니다
--   팝업(샘플): 모름(null)

alter table public.festivals add column if not exists indoor boolean;

update public.festivals set indoor = false where kind = 'festival' and indoor is null;
