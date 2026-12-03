"""특별한 제주 시드 도구: 원본 한 줄 → DB 행. 인터넷 없이 원본과 같은 모양의 줄을 직접 적어 확인합니다."""

import pytest

from tools import local_seed as S


@pytest.mark.parametrize(("cycle", "days"), [("2일+7일", [2, 7]), ("5일+10일", [5, 10]), ("매일", [])])
def test_parse_market_days(cycle, days):
    assert S.parse_market_days(cycle) == days


@pytest.mark.parametrize(("m", "effort"), [(50, "가볍게"), (51, "보통"), (150, "보통"), (151, "땀 좀 나요")])
def test_effort(m, effort):
    assert S.effort_of(m) == effort


@pytest.mark.parametrize(("n", "crowd"), [(7445, "한적해요"), (87087, "보통"), (703064, "붐벼요")])
def test_crowd(n, crowd):
    assert S.crowd_of(n) == crowd


def test_small_helpers():
    assert S.norm_name("송악산(절울이)") == "송악산" and S.norm_name("가시오름 ") == "가시오름"
    assert S.split_menus("오분작돌솥밥,소라.성게솥밥") == ["오분작돌솥밥", "소라·성게솥밥"]
    assert S.course_sort_key("1") < S.course_sort_key("1-1") < S.course_sort_key("2") < S.course_sort_key("18-2")
    assert S.fee_label("0") == "무료" and S.fee_label("2000") == "2,000원"


def market(name, kind, cycle):
    return {"시장명": name, "시장유형": kind, "시장개설주기": cycle, "소재지도로명주소": "제주특별자치도 서귀포시 어딘가",
            "위도": "33.25", "경도": "126.42", "점포수": "120", "주차장보유여부": "Y", "공중화장실보유여부": "N", "홈페이지주소": ""}


def test_market_rows_skip_daily_and_fix_jungmun():
    rows = S.market_rows([market("표선오일시장", "5일장", "2일+7일"), market("동문시장", "상설장", "매일"),
                          market("중문오일시장", "상설장", "매일")])
    assert [r["name"] for r in rows] == ["표선오일시장", "중문오일시장"]
    assert rows[1]["extra"]["market_days"] == [3, 8]   # 원본 오류를 고치기 표로
    assert rows[0]["tags"] == ["주차장"] and rows[0]["region"] == "서귀포시"


def test_oreum_rows_join_seogwipo_facilities():
    items = [{"오름영문명": "songak", "오름명": "송악산", "위치": "서귀포시 대정읍 상모리", "비고(m)": "104", "표고(m)": "104",
              "경도": "126.29", "위도": "33.20", "설명": "바다 옆 오름"},
             {"오름영문명": "abu", "오름명": "아부오름", "위치": "제주시 구좌읍 송당리", "비고(m)": "51", "표고(m)": "301.4",
              "경도": "126.77", "위도": "33.44", "설명": "둥근 화구"}]
    seogwipo = [{"오름명": "송악산(절울이)", "주차장": "Y", "화장실": "Y"}]
    rows = {r["name"]: r for r in S.oreum_rows(items, seogwipo)}
    assert rows["송악산"]["extra"]["oreum"]["parking"] is True
    assert rows["아부오름"]["extra"]["oreum"]["parking"] is None   # 제주시는 모름
    assert rows["아부오름"]["id"] == "oreum-abu" and rows["아부오름"]["region"] == "제주시"


def test_beach_rows_use_last_year_and_need_point():
    item = {"행정시": "제주시", "해변명": "함덕", "백사장길이(미터)": "117", "샤워장": "2", "주차장(대)": "210",
            "2024년 이용객": "425595", "2025년 이용객": "703064"}
    row = S.beach_rows([item])[0]
    assert row["extra"]["beach"]["visitors_last_year"] == 703064 and row["tags"] == ["붐벼요", "샤워장"]
    with pytest.raises(RuntimeError):
        S.beach_rows([{**item, "해변명": "모르는해변"}])


def test_olle_rows_branch_island_and_dash():
    items = [{"코스별": "3코스", "코스명": "온평?표선(A)", "거리": "19.9km", "소요시간정보": "6~7시간",
              "시종점정보": "온평포구-표선해비치해변"},
             {"코스별": "10-1코스", "코스명": "가파도", "거리": "4.3km", "소요시간정보": "1~2시간", "시종점정보": "상동포구-하동포구"}]
    a, gapa = S.olle_rows(items)
    assert a["id"] == "olle-3a" and "온평-표선(A)" in a["name"] and a["region"] == "서귀포시"
    assert a["extra"]["course"]["start"] == "온평포구" and a["extra"]["course"]["end"] == "표선해비치해변"
    assert gapa["tags"] == ["섬 코스", "짧은 길"] and gapa["region"] == "서귀포시"


def test_sql_escapes_quotes():
    row = S.row("food", "food-x", "할망's 식당", "제주특별자치도 제주시", 33.5, 126.5, "소개", ["국"], [], {"menus": ["국"]})
    sql = S.to_sql([row], "2026-12-03")
    assert "'할망''s 식당'" in sql and "::jsonb" in sql
