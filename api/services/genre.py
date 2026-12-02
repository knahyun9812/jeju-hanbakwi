"""문화생활 행사 하나가 "분야별로 보기"의 어느 칸(genre)에 들어가는지 정합니다.

kind 는 "기간을 어떻게 읽는지"(축제 · 스포츠는 해마다, 전시 · 공연 · 팝업은 한 번)라서 그대로 두고,
genre 는 "무엇을 하러 가는지"를 따로 적습니다. 칸 이름은 docs/api.md 의 Festival.genre.

정하는 순서
  1. GENRE_CORRECTIONS 에 적힌 행사 → 그 칸 (규칙이 틀린 곳은 규칙을 늘리지 말고 여기에 한 줄)
  2. 팝업 → popup (팝업은 따로 한 칸), 문화공간(장소) → space
  3. 이름 · 태그에 든 낱말 → GENRE_WORDS 의 위에서부터 처음 맞는 칸
  4. 아무 낱말도 없으면 kind 그대로 (KIND_GENRE)
장소(place)는 보지 않습니다. "조랑말체험공원"처럼 장소 이름의 낱말에 끌려가지 않게 하려는 것입니다.
"""

import re

GENRES = ("art", "music", "film", "festival", "hobby", "space", "nature", "heritage", "popup")

# 낱말이 없을 때 kind 로 정하는 칸
KIND_GENRE = {
    "exhibition": "art",
    "performance": "music",
    "festival": "festival",
    "sport": "nature",
    "popup": "popup",
    "space": "space",
}

# 위에서부터 차례로 봅니다. "민속자연사박물관 … 시네마 천국"은 영화 쪽이 먼저라 film.
GENRE_WORDS = [
    ("film", re.compile(r"영화제|독립영화|시네마|상영회|필름")),
    ("heritage", re.compile(r"4\.3|민속|전통|향토|역사|관아|김만덕|시조|사경|민화|民畵|굿(?!즈)")),
    ("hobby", re.compile(r"만들기|공예|클래스|원데이|워크숍|체험|특강")),
    ("nature", re.compile(r"숲|요가|생태|걷기|트레킹|오름|올레")),
    ("space", re.compile(r"서점|책방|북카페|도서관|복합문화공간")),
]

# 행사 id → 칸. 규칙으로 잘못 나뉜 행사만 적습니다.
GENRE_CORRECTIONS: dict[str, str] = {
    "jac-19475": "music",  # 아이숲 천사들의 재롱잔치 — "아이숲"은 어린이집 이름이라 숲 체험이 아님
}


def genre_of(row: dict) -> str:
    fixed = GENRE_CORRECTIONS.get(str(row.get("id")))
    if fixed:
        return fixed
    kind = row.get("kind")
    if kind in ("popup", "space"):
        return kind  # 팝업 · 문화공간은 이름에 어떤 낱말이 있어도 그 칸
    text = " ".join([row.get("name") or "", *(row.get("tags") or [])])
    for genre, words in GENRE_WORDS:
        if words.search(text):
            return genre
    return KIND_GENRE.get(kind, "festival")
