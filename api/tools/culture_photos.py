"""포스터가 없는 전시 · 공연에 붙일 "분위기 사진" — Wikimedia Commons 의 CC0 · 퍼블릭 도메인만.

행사 이름의 낱말(오케스트라, 합창, 서예 …)로 어울리는 사진을 고릅니다. 행사 현장 사진이 아니라 분위기 사진입니다.
사진은 2026-12-01 Commons 의 라이선스 정보(LicenseShortName)로 CC0 · 퍼블릭 도메인인지 확인했습니다.
사진을 더하려면 PHOTOS 에 한 줄, 고르는 규칙은 KEYWORDS 에 한 줄 더합니다(위에서부터 먼저 맞는 것을 씀).
"""

_THUMB = "https://upload.wikimedia.org/wikipedia/commons/thumb/"
_PAGE = "https://commons.wikimedia.org/wiki/File:"

# 이름 → (960px 썸네일 경로, 원본 설명 쪽 파일 이름, 라이선스, 사진 설명)
PHOTOS = {
    "orchestra": (
        "5/53/Great_Amber_Concert_Hall%2C_Liep%C4%81ja_Symphony_Orchestra%2C_Duo_Amal%2C_Matthias_Manasi.jpg/960px-Great_Amber_Concert_Hall%2C_Liep%C4%81ja_Symphony_Orchestra%2C_Duo_Amal%2C_Matthias_Manasi.jpg",
        "Great_Amber_Concert_Hall,_Liep%C4%81ja_Symphony_Orchestra,_Duo_Amal,_Matthias_Manasi.jpg",
        "CC0", "공연장 무대의 오케스트라",
    ),
    "piano": (
        "4/48/Great_Amber_Concert_Hall%2C_Liep%C4%81ja_Symphony_Orchestra%2C_Matthias_Manasi%2C_Beethoven.jpg/960px-Great_Amber_Concert_Hall%2C_Liep%C4%81ja_Symphony_Orchestra%2C_Matthias_Manasi%2C_Beethoven.jpg",
        "Great_Amber_Concert_Hall,_Liep%C4%81ja_Symphony_Orchestra,_Matthias_Manasi,_Beethoven.jpg",
        "CC0", "피아노와 오케스트라 연주 무대",
    ),
    "choir": (
        "2/21/Las_Pi%C3%B1as_Boys_Choir_at_the_PhilAm_Concert.jpg/960px-Las_Pi%C3%B1as_Boys_Choir_at_the_PhilAm_Concert.jpg",
        "Las_Pi%C3%B1as_Boys_Choir_at_the_PhilAm_Concert.jpg",
        "CC0", "무대에 선 합창단",
    ),
    "dance": (
        "d/d8/Teatro_Artur_Azevedo%2C_S%C3%A3o_Lu%C3%ADs%2C_children%27s_ballet.jpg/960px-Teatro_Artur_Azevedo%2C_S%C3%A3o_Lu%C3%ADs%2C_children%27s_ballet.jpg",
        "Teatro_Artur_Azevedo,_S%C3%A3o_Lu%C3%ADs,_children%27s_ballet.jpg",
        "CC0", "극장 무대의 발레 공연",
    ),
    "band": (
        "6/64/Jazz_concert_at_Grant%27s_Tomb_%287a23dc9f-d740-4bfb-b59f-c43ab8afd42c%29.jpg/960px-Jazz_concert_at_Grant%27s_Tomb_%287a23dc9f-d740-4bfb-b59f-c43ab8afd42c%29.jpg",
        "Jazz_concert_at_Grant%27s_Tomb_(7a23dc9f-d740-4bfb-b59f-c43ab8afd42c).jpg",
        "퍼블릭 도메인", "저녁 야외 재즈 공연",
    ),
    "stone": (
        "5/57/Dol_Hareubangs_in_Jeju_Stone_Park_01.jpg/960px-Dol_Hareubangs_in_Jeju_Stone_Park_01.jpg",
        "Dol_Hareubangs_in_Jeju_Stone_Park_01.jpg",
        "CC0", "제주돌문화공원의 돌하르방",
    ),
    "brush": (
        "4/4c/2025_USFK_Cultural_Experiance_Tour_%289444748%29.jpg/960px-2025_USFK_Cultural_Experiance_Tour_%289444748%29.jpg",
        "2025_USFK_Cultural_Experiance_Tour_(9444748).jpg",
        "퍼블릭 도메인", "붓으로 그림을 그리는 손",
    ),
    "painting": (
        "b/b7/Apoth%C3%A9ose_de_Delacroix%2C_par_Paul_C%C3%A9zanne.jpg/960px-Apoth%C3%A9ose_de_Delacroix%2C_par_Paul_C%C3%A9zanne.jpg",
        "Apoth%C3%A9ose_de_Delacroix,_par_Paul_C%C3%A9zanne.jpg",
        "퍼블릭 도메인", "세잔의 그림(들라크루아 예찬)",
    ),
    "print": (
        "4/49/Ando_Hiroshige_-_Evening_Snow_at_Kambara_%28number_sixteen_of_the_series_Fifty-three_Stations_-_1985.317_-_Cleveland_Museum_of_Art.tif/lossy-page1-960px-Ando_Hiroshige_-_Evening_Snow_at_Kambara_%28number_sixteen_of_the_series_Fifty-three_Stations_-_1985.317_-_Cleveland_Museum_of_Art.tif.jpg",
        "Ando_Hiroshige_-_Evening_Snow_at_Kambara_(number_sixteen_of_the_series_Fifty-three_Stations_-_1985.317_-_Cleveland_Museum_of_Art.tif",
        "CC0", "목판화(히로시게, 저녁 눈)",
    ),
    "gallery": (
        "7/77/MC_Macau_Cotai_Galaxy_mall_room_%E9%8A%80%E6%B2%B3%E8%97%9D%E8%90%83_GalaxyArt_Exhibition_Hall_%E6%9C%B1%E7%82%B3%E4%BB%81_Zhu_BingRen%27s_Copper_Art_March_2026_N13P_01.jpg/960px-MC_Macau_Cotai_Galaxy_mall_room_%E9%8A%80%E6%B2%B3%E8%97%9D%E8%90%83_GalaxyArt_Exhibition_Hall_%E6%9C%B1%E7%82%B3%E4%BB%81_Zhu_BingRen%27s_Copper_Art_March_2026_N13P_01.jpg",
        "MC_Macau_Cotai_Galaxy_mall_room_%E9%8A%80%E6%B2%B3%E8%97%9D%E8%90%83_GalaxyArt_Exhibition_Hall_%E6%9C%B1%E7%82%B3%E4%BB%81_Zhu_BingRen%27s_Copper_Art_March_2026_N13P_01.jpg",
        "CC0", "미술 전시장 입구",
    ),
}

# (이름에 들어 있으면, 쓸 사진). 위에서부터 먼저 맞는 것을 씁니다.
KEYWORDS = [
    (("피아노", "리스트", "독주"), "piano"),
    (("합창", "성악", "독창", "시조", "콰이어"), "choir"),
    (("무용", "발레", "댄스", "호두까기", "난타", "재롱", "발표회"), "dance"),
    (("재즈", "밴드", "블루스", "지브리", "콘서트", "페스티벌"), "band"),
    (("판화",), "print"),
    (("서예", "서화", "묵", "서각", "사경", "문인화", "각자", "민화", "民畵", "붓"), "brush"),
    (("수채", "워터칼라", "스케치", "회화", "그림"), "painting"),
]

# 이름으로 못 고르면: 공연은 오케스트라, 전시는 미술 전시장 (돌문화공원 전시는 돌하르방)
DEFAULTS = {"performance": "orchestra", "exhibition": "gallery"}


def stock_photo(name: str, kind: str, venue_key: str) -> dict:
    """행사 이름 · 분야 · 장소 → {url, alt, license, page}"""
    key = "stone" if venue_key == "stone" else next(
        (photo for words, photo in KEYWORDS if any(w in name for w in words)), DEFAULTS[kind]
    )
    thumb, file_name, license_name, alt = PHOTOS[key]
    return {"url": _THUMB + thumb, "alt": f"{alt} (분위기 사진)", "license": license_name, "page": _PAGE + file_name}
