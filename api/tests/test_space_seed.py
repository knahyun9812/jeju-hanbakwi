# 문화공간 seed 도구(tools/space_seed.py): 인터넷 없이 원본 모양의 작은 예시로 시험합니다.
from tools import space_seed as s

LIBRARY_HTML = """
<table><tr><th>도서관명</th><th>시도명</th><th>시군구명</th><th>도서관유형</th><th>휴관일</th>
<th>평일운영시작시각</th><th>평일운영종료시각</th><th>토요일운영시작시각</th><th>토요일운영종료시각</th>
<th>열람좌석수</th><th>자료수(도서)</th><th>소재지도로명주소</th><th>홈페이지주소</th><th>위도</th><th>경도</th><th>데이터기준일자</th></tr>
<tr><td class="just-pc">애월도서관</td><td>제주특별자치도</td><td>제주시</td><td>공공도서관</td>
<td>금요일+설연휴+「관공서의 공휴일에 관한 규정」제3조제1항제2호에 따른 대체공휴일</td>
<td>09:00</td><td>20:00</td><td>09:00</td><td>18:00</td><td>181</td><td>66795</td>
<td>제주특별자치도 제주시 애월읍 일주서로 6339</td><td>http://lib.jeju.go.kr/</td><td>33.46332164</td><td>126.3313092</td><td>2026-10-14</td></tr>
<tr><td>애월도서관</td><td>제주특별자치도</td><td>제주시</td><td>공공도서관</td><td>금요일</td>
<td>09:00</td><td>20:00</td><td></td><td></td><td>181</td><td>60000</td>
<td>제주특별자치도 제주시 애월읍 일주서로 6339</td><td></td><td>33.46332164</td><td>126.3313092</td><td>2025-10-14</td></tr>
<tr><td>웃토산작은도서관</td><td>제주특별자치도</td><td>서귀포시</td><td>작은도서관</td><td></td>
<td></td><td></td><td></td><td></td><td></td><td></td>
<td>제주특별자치도 서귀포시 표선면 중산간동로 5570번길2</td><td></td><td>33.3</td><td>126.8</td><td>2026-10-14</td></tr>
<tr><td>좌표없는도서관</td><td>제주특별자치도</td><td>제주시</td><td>공공도서관</td><td></td>
<td></td><td></td><td></td><td></td><td></td><td></td>
<td>제주특별자치도 제주시 어딘가 1</td><td></td><td></td><td></td><td>2026-10-14</td></tr>
</table>
"""

BOOKSTORE_CSV = (
    "시설명,대분류명,중분류명,지번주소,법정동코드,행정동코드,도로명코드,도로명주소,시설위도,시설경도\n"
    "어린이전문서점곰솔,아동서점,아동서적,제주특별자치도 제주시 이도일동 1736-16,1,1,1,제주특별자치도 제주시 중앙로 207,126.5293061,33.5011457\n"
    "웅진씽크빅,아동서점,아동서적,제주특별자치도 제주시 외도이동 235-3,1,1,1,제주특별자치도 제주시 도근내길 27,126.43,33.49\n"
    "서울서점,아동서점,아동서적,서울특별시 중구 1,1,1,1,서울특별시 중구 세종대로 1,126.97,37.56\n"
).encode("cp949")


def test_library_rows_keep_public_newest_and_shorten_text():
    rows = s.library_rows(s.parse_library_html(LIBRARY_HTML))
    assert [r["name"] for r in rows] == ["애월도서관"]  # 작은도서관 · 좌표 없는 곳은 빼고, 두 번 있는 곳은 한 번만
    lib = rows[0]
    assert lib["summary"] == "공공도서관 · 책 66,795권 · 열람석 181석"  # 가장 새 줄(2026)의 숫자
    assert lib["highlights"] == ["쉬는 날 금요일 · 설 연휴 · 대체공휴일", "여는 시간 평일 09:00~20:00 · 토 09:00~18:00"]
    assert (lib["region"], lib["place"], lib["icon"]) == ("제주시", "애월읍 일주서로 6339", "library")
    assert lib["id"].startswith("lib-") and lib["id"] == s.short_id("lib", "애월도서관", "제주특별자치도 제주시 애월읍 일주서로 6339")


def test_bookstore_rows_only_jeju_fix_swapped_coords_and_skip_non_bookstores():
    rows = s.bookstore_rows(s.parse_bookstore_csv(BOOKSTORE_CSV))
    assert [r["name"] for r in rows] == ["어린이전문서점곰솔"]
    assert (rows[0]["lat"], rows[0]["lng"]) == (33.5011457, 126.5293061)  # 원본은 위도 · 경도가 뒤바뀜
    assert rows[0]["icon"] == "book"


def test_sql_has_no_dates_and_is_space():
    sql = s.to_sql(s.space_rows(), "2026-12-02")
    assert "'space', '공공데이터'" in sql
    assert ", null, null, " in sql  # start_date · end_date 비움
    assert "on conflict (id) do update" in sql
    assert sql.count("\n  ('space-") == len(s.SPACES)


def test_text_with_quote_is_escaped():
    row = {**s.space_rows()[0], "summary": "작가's 방"}
    assert "'작가''s 방'" in s.to_sql([row], "2026-12-02")


def test_close_days_spacing():
    assert s.close_days("매주월요일+추석연휴") == "매주 월요일 · 추석 연휴"
    assert s.close_days("매주 월요일") == "매주 월요일"


def test_seed_file_rows_are_spaces_in_jeju():
    import re
    from pathlib import Path

    sql = (Path(__file__).parents[2] / "supabase" / "seed_spaces.sql").read_text(encoding="utf-8")
    rows = [line for line in sql.splitlines() if line.startswith("  ('")]
    assert len(rows) >= 30
    ids = [line.split("'")[1] for line in rows]
    assert len(ids) == len(set(ids))  # 같은 곳이 두 번 들어가지 않음
    for line in rows:
        assert "'space', '공공데이터'" in line
        lat, lng = map(float, re.search(r"'(?:제주시|서귀포시)', '[^']*', ([\d.]+), ([\d.]+), null, null", line).groups())
        assert 33.1 < lat < 33.6 and 126.1 < lng < 127.0, line[:40]
