"""분야별로 보기 칸(genre) 정하기: 팝업 · 낱말 · kind · 바로잡기 표."""

from services import genre as g
from services.genre import GENRES, genre_of


def row(kind, name, tags=(), id="x", place=""):
    return {"id": id, "kind": kind, "name": name, "tags": list(tags), "place": place}


def test_kind_decides_when_no_words():
    assert genre_of(row("exhibition", "이순려 개인전 <홈잉Homing>")) == "art"
    assert genre_of(row("performance", "제주체임버오케스트라 제60회 정기연주회")) == "music"
    assert genre_of(row("festival", "보목 자리돔축제")) == "festival"
    assert genre_of(row("sport", "서귀포 겨울바다 국제펭귄 수영대회")) == "nature"


def test_popup_is_its_own_box_even_with_words():
    # 이름에 "만들기"가 있어도 팝업은 팝업 칸에
    assert genre_of(row("popup", "어린이 장난감 만들기 팝업")) == "popup"
    assert genre_of(row("popup", "전통 찻집 겨울 팝업")) == "popup"


def test_words_in_name_or_tags():
    assert genre_of(row("exhibition", "4.3과 그리움 \"우리 아버지\"")) == "heritage"
    assert genre_of(row("festival", "제주목 관아 야간개장")) == "heritage"
    assert genre_of(row("performance", "제3회 전국시조경창대회")) == "heritage"
    assert genre_of(row("performance", "설문대 행복특강")) == "hobby"
    assert genre_of(row("festival", "제주 독립영화제")) == "film"
    assert genre_of(row("exhibition", "동네 책방 사진전")) == "space"
    assert genre_of(row("festival", "숲속 요가 주간")) == "nature"
    assert genre_of(row("festival", "어느 축제", tags=["전통문화"])) == "heritage"


def test_film_comes_before_heritage():
    assert genre_of(row("exhibition", "민속자연사박물관 제157회 특별전 <칠성통 시네마 천국>")) == "film"


def test_place_words_are_ignored():
    # 장소 "조랑말체험공원"의 "체험"에 끌려 체험 · 취미로 가지 않음
    assert genre_of(row("festival", "서귀포 유채꽃축제", place="조랑말체험공원 일대")) == "festival"


def test_goods_is_not_gut():
    # "굿"(굿판)은 전통이지만 "굿즈"는 아님
    assert genre_of(row("exhibition", "한국의 굿 사진전")) == "heritage"
    assert genre_of(row("exhibition", "캐릭터 굿즈 원화전")) == "art"


def test_corrections_win(monkeypatch):
    monkeypatch.setitem(g.GENRE_CORRECTIONS, "abc", "film")
    assert genre_of(row("performance", "지브리 영화음악 콘서트", id="abc")) == "film"


def test_every_answer_is_a_known_genre():
    for kind in ["festival", "popup", "exhibition", "performance", "sport", "unknown"]:
        assert genre_of(row(kind, "아무 이름")) in GENRES


def test_space_is_always_space():
    # 문화공간은 이름에 "역사"가 있어도 문화공간 칸
    assert genre_of(row("space", "제주 역사 도서관")) == "space"
