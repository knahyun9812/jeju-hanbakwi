"""테스트용 가짜 DB. repo.SupabaseRepo 와 같은 함수를 메모리 안에서 흉내 냅니다."""


def make_spot(spot_id: int, title: str, category: str, area: str, theme_tags: list[str], indoor: bool) -> dict:
    """필드는 schemas.Spot 과 같습니다."""
    return {
        "id": spot_id,
        "title": title,
        "category": category,
        "area": area,
        "address": f"제주특별자치도 {title}",
        "lat": 33.4,
        "lng": 126.5,
        "image_url": None,
        "image_credit": None,
        "image_source_url": None,
        "overview": f"{title} 소개 글입니다.",
        "one_liner": f"{title} 한 줄 소개입니다.",
        "theme_tags": theme_tags,
        "indoor": indoor,
    }


# 테스트 안에 직접 적은 관광지 12건
SPOTS = [
    make_spot(1, "성산일출봉", "관광지", "동부", ["바다", "오름", "사진"], False),
    make_spot(2, "만장굴", "관광지", "동부", [], True),
    make_spot(3, "협재해수욕장", "관광지", "서부", ["바다", "아이와"], False),
    make_spot(4, "천지연폭포", "관광지", "서귀포시", ["숲", "폭포"], False),
    make_spot(5, "오설록 티뮤지엄", "문화시설", "서부", ["박물관", "카페"], True),
    make_spot(6, "아쿠아플라넷 제주", "문화시설", "동부", ["아이와"], True),
    make_spot(7, "국립제주박물관", "문화시설", "제주시", ["박물관", "체험", "역사", "아이와"], True),
    make_spot(8, "사려니숲길", "관광지", "동부", ["숲"], False),
    make_spot(9, "새별오름", "관광지", "서부", ["오름"], False),
    make_spot(10, "카멜리아힐", "관광지", "서부", ["사진"], False),
    make_spot(11, "동문재래시장", "쇼핑", "제주시", ["시장"], False),
    make_spot(12, "흑돼지거리", "음식점", "제주시", [], False),
]


def make_festival_row(festival_id: str, kind: str, start: str, end: str, tags: list[str], image: bool = True) -> dict:
    """필드는 supabase/migrations/003_festivals.sql 의 한 행과 같습니다."""
    return {
        "id": festival_id,
        "kind": kind,
        "source": "공공데이터" if kind == "festival" else "직접 입력",
        "icon": "store" if kind == "popup" else "flower",
        "name": f"{festival_id} 이름",
        "region": "서귀포시",
        "place": "어딘가",
        "lat": 33.3,
        "lng": 126.6,
        "start_date": start,
        "end_date": end,
        "homepage": None,
        "summary": "소개",
        "highlights": ["즐길 거리"],
        "tags": tags,
        "image_url": "https://upload.wikimedia.org/x.jpg" if image else None,
        "image_alt": "사진 설명" if image else None,
        "image_license": "CC0" if image else None,
        "image_page": "https://commons.wikimedia.org/wiki/File:x.jpg" if image else None,
        "updated_at": "2026-12-01T00:00:00+00:00",
    }


# 시작 날짜 순서 (진짜 repo 도 이 순서로 돌려줍니다)
FESTIVAL_ROWS = [
    make_festival_row("canola", "festival", "2026-04-04", "2026-04-05", ["꽃"]),
    make_festival_row("street-art", "festival", "2026-09-04", "2026-11-13", ["공연"], image=False),
    make_festival_row("winter-popup", "popup", "2026-12-20", "2027-01-10", ["먹거리"]),
]


def make_local_row(place_id: str, section: str, name: str, extra: dict, sort_key: int = 0) -> dict:
    """필드는 supabase/migrations/009_local_places.sql 의 한 행과 같습니다."""
    return {
        "id": place_id, "section": section, "sort_key": sort_key, "icon": "store", "name": name, "region": "제주시",
        "address": "제주특별자치도 어딘가", "lat": 33.5, "lng": 126.5, "summary": "소개", "tags": [], "homepage": None,
        "source": "공공데이터", "extra": extra,
    }


# 일부러 칸 순서를 섞어 둡니다(서버가 칸 순서로 다시 놓는지 보려고)
LOCAL_ROWS = [
    make_local_row("myth-a", "myth", "삼성혈", {"info": []}),
    make_local_row("olle-2", "olle", "올레 2코스", {"course": {"number": "2"}}, 200),
    make_local_row("olle-1", "olle", "올레 1코스", {"course": {"number": "1"}}, 100),
    make_local_row("market-a", "market", "제주시민속오일시장", {"market_days": [2, 7], "info": [{"label": "장날", "value": "2 · 7일"}]}),
    make_local_row("food-a", "food", "갯것이", {"menus": ["성게국"]}),
]


class FakeRepo:
    def __init__(self):
        self.spots = [dict(spot) for spot in SPOTS]
        self.festivals = [dict(row) for row in FESTIVAL_ROWS]
        self.local_places = [dict(row) for row in LOCAL_ROWS]
        self.ai_tips = {}
        self.help_usage = {}   # (user_id, day) → 횟수
        self.reviews = []      # 후기 행 (011_reviews.sql 모양)
        self.review_reports = set()   # (review_id, user_id)
        self._clock = 0        # created_at 이 차례대로 커지게 (최신 순 정렬 확인용)

    def get_help_usage(self, user_id, day):
        return self.help_usage.get((user_id, day), 0)

    def add_help_usage(self, user_id, day):
        self.help_usage[(user_id, day)] = self.get_help_usage(user_id, day) + 1
        return self.help_usage[(user_id, day)]

    # ---------- 후기 ----------
    def _now(self):
        self._clock += 1
        return f"2026-12-07T00:00:{self._clock:02d}+00:00"

    def list_reviews(self, kind, place_id, limit=50):
        rows = [r for r in self.reviews if r["kind"] == kind and r["place_id"] == place_id and not r["hidden"]]
        return sorted(rows, key=lambda r: r["created_at"], reverse=True)[:limit]

    def get_review(self, review_id):
        return next((r for r in self.reviews if r["id"] == review_id), None)

    def find_my_review(self, user_id, kind, place_id):
        return next(
            (r for r in self.reviews if (r["user_id"], r["kind"], r["place_id"]) == (user_id, kind, place_id)), None
        )

    def add_review(self, row):
        now = self._now()
        saved = {"id": len(self.reviews) + 1, "hidden": False, "created_at": now, "updated_at": now, **row}
        self.reviews.append(saved)
        return dict(saved)

    def update_my_review(self, user_id, review_id, fields):
        row = self.get_review(review_id)
        if row is None or row["user_id"] != user_id:
            return None
        row.update(fields, updated_at=self._now())
        return dict(row)

    def delete_my_review(self, user_id, review_id):
        row = self.get_review(review_id)
        if row is None or row["user_id"] != user_id:
            return False
        self.reviews.remove(row)
        return True

    def add_review_report(self, review_id, user_id):
        self.review_reports.add((review_id, user_id))
        return sum(1 for rid, _ in self.review_reports if rid == review_id)

    def hide_review(self, review_id):
        self.get_review(review_id)["hidden"] = True

    def list_local_places(self, section=None):
        rows = [r for r in self.local_places if section in (None, r["section"])]
        return sorted(rows, key=lambda r: (r["sort_key"], r["name"]))

    def get_local_place(self, place_id):
        return next((r for r in self.local_places if r["id"] == place_id), None)

    def list_festivals(self):
        return self.festivals

    def get_festival(self, festival_id):
        return next((f for f in self.festivals if f["id"] == festival_id), None)

    def get_ai_tips(self, festival_id):
        return self.ai_tips.get(festival_id)

    def save_ai_tips(self, festival_id, tips, model):
        self.ai_tips[festival_id] = {"festival_id": festival_id, "tips": tips, "model": model}

    def list_spots(self, page=1, size=20):
        start = (page - 1) * size
        return self.spots[start : start + size], len(self.spots)

    def get_spot(self, spot_id):
        return next((s for s in self.spots if s["id"] == spot_id), None)
