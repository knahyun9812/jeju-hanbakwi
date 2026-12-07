"""DB(Supabase)에 묻고 답을 받아 오는 곳. (저장소 패턴)

서버의 다른 파일은 DB 를 직접 만지지 않고 여기 있는 함수만 부릅니다.
=> DB 가 바뀌어도 이 파일만 고치면 되고, 테스트에서는 가짜(tests/fakes.py)로 바꿔 끼울 수 있습니다.

다른 파일이 기대하는 함수는 아래가 전부입니다. 가짜 DB 도 이 이름과 모양만 맞추면 됩니다.
  list_spots(page, size) → (목록, 전체 개수)
  get_spot(spot_id) → 한 곳 또는 None
  list_festivals() → 축제 · 팝업 · 전시 · 공연 행 목록 (시작 날짜 순)
  get_festival(festival_id) → 한 행 또는 None
  get_ai_tips(festival_id) → 저장해 둔 AI 꿀팁 행 또는 None
  save_ai_tips(festival_id, tips, model) → 저장
  list_local_places(section) → 특별한 제주 행 목록 (칸 안 순서 → 이름 순)
  get_local_place(place_id) → 한 행 또는 None
  get_help_usage(user_id, day) → 그날 서버 키로 쓴 도움말 AI 횟수
  add_help_usage(user_id, day) → 한 번 더 센 뒤 횟수
  list_reviews(kind, place_id, limit) → 숨기지 않은 후기 행 (최신 순)
  get_review(review_id) → 한 행 또는 None
  find_my_review(user_id, kind, place_id) → 내 후기 행 또는 None
  add_review(row) → 저장된 행
  update_my_review(user_id, review_id, fields) → 고친 행 또는 None (내 글이 아니면 None)
  delete_my_review(user_id, review_id) → 지웠는지
  add_review_report(review_id, user_id) → 그 후기를 신고한 서로 다른 사람 수
  hide_review(review_id) → 숨김
  is_suspended(user_id) → 관리자가 이용 정지했는지
관리자(012_admin.sql) — 목록은 (그 쪽 행, 조건에 맞는 전체 수)
  admin_list_users(q, offset, size) · set_suspended(user_id, suspended) → admin_users 행 또는 None
  admin_list_places(table, q, hidden, offset, size) · admin_get_place(table, id)
  add_place(table, row) · update_place(table, id, fields) → 행 또는 None   (table: festivals · local_places)
  admin_list_reviews(q, hidden, offset, size) · admin_get_review(id) → admin_reviews 행
  set_review_hidden(review_id, hidden) · clear_review_reports(review_id)
"""

from datetime import datetime, timezone
from functools import lru_cache

from supabase import Client, ClientOptions, create_client

from config import settings


@lru_cache
def get_client() -> Client:
    """Supabase 연결은 한 번만 만들어 계속 씁니다."""
    if not settings.supabase_url or not settings.supabase_service_role_key:
        raise RuntimeError("api/.env 에 SUPABASE_URL 과 SUPABASE_SERVICE_ROLE_KEY 를 넣어 주세요.")
    # DB 가 꺼져 있을 때 기본값(다시 시도 + 120초)이면 요청 하나가 20초 넘게 매달립니다.
    # 화면이 오래 기다리지 않고 바로 오류 안내를 보이도록, 다시 시도하지 않고 10초에서 끊습니다.
    options = ClientOptions(postgrest_client_timeout=10, postgrest_client_retry=False)
    return create_client(settings.supabase_url, settings.supabase_service_role_key, options=options)


class SupabaseRepo:
    def __init__(self, client: Client):
        self.db = client

    # ---------- 관광지 ----------
    def list_spots(self, page=1, size=20):
        """관광지를 id 순서로 쪽을 나눠 돌려줍니다. → (목록, 전체 개수)"""
        query = self.db.table("spots").select("*", count="exact")
        start = (page - 1) * size
        result = query.order("id").range(start, start + size - 1).execute()
        return result.data, result.count or 0

    def get_spot(self, spot_id: int):
        result = self.db.table("spots").select("*").eq("id", spot_id).limit(1).execute()
        return result.data[0] if result.data else None

    # ---------- 지역축제 · 팝업 ----------
    def list_festivals(self):
        """축제 · 팝업 테이블의 행을 시작 날짜 순서로 모두 돌려줍니다. 관리자가 숨긴 곳은 뺍니다. (모양 바꾸기는 services/festivals.py)"""
        result = (
            self.db.table("festivals").select("*").eq("hidden", False).order("start_date").order("id").execute()
        )
        return result.data

    def get_festival(self, festival_id: str):
        result = self.db.table("festivals").select("*").eq("id", festival_id).eq("hidden", False).limit(1).execute()
        return result.data[0] if result.data else None

    # ---------- 특별한 제주 (009_local_places.sql) ----------
    def list_local_places(self, section: str | None = None):
        """특별한 제주 행을 칸 안 순서(sort_key) → 이름 순으로. section 을 주면 그 칸만. (모양 바꾸기는 services/local_places.py)"""
        query = self.db.table("local_places").select("*").eq("hidden", False)   # 관리자가 숨긴 곳은 빼기
        if section:
            query = query.eq("section", section)
        return query.order("sort_key").order("name").execute().data

    def get_local_place(self, place_id: str):
        result = self.db.table("local_places").select("*").eq("id", place_id).eq("hidden", False).limit(1).execute()
        return result.data[0] if result.data else None

    # ---------- AI 꿀팁 저장 (005_festival_ai_tips.sql) ----------
    def get_ai_tips(self, festival_id: str):
        result = self.db.table("festival_ai_tips").select("*").eq("festival_id", festival_id).limit(1).execute()
        return result.data[0] if result.data else None

    def save_ai_tips(self, festival_id: str, tips: list[str], model: str):
        self.db.table("festival_ai_tips").upsert({"festival_id": festival_id, "tips": tips, "model": model}).execute()

    # ---------- 도움말 AI 무료 횟수 (010_help_ai_usage.sql) — 항상 user_id 조건 ----------
    def get_help_usage(self, user_id: str, day: str) -> int:
        result = (
            self.db.table("help_ai_usage").select("count").eq("user_id", user_id).eq("day", day).limit(1).execute()
        )
        return result.data[0]["count"] if result.data else 0

    def add_help_usage(self, user_id: str, day: str) -> int:
        """한 번 더 셉니다. → 더한 뒤 횟수. (읽고 쓰기라 동시에 여러 번 오면 한두 번 덜 셀 수 있음)"""
        count = self.get_help_usage(user_id, day) + 1
        self.db.table("help_ai_usage").upsert({"user_id": user_id, "day": day, "count": count}).execute()
        return count


    # ---------- 후기 (011_reviews.sql) — 고치기 · 지우기는 항상 user_id 조건 ----------
    def list_reviews(self, kind: str, place_id: str, limit: int = 50):
        result = (
            self.db.table("reviews").select("*")
            .eq("kind", kind).eq("place_id", place_id).eq("hidden", False)
            .order("created_at", desc=True).order("id", desc=True).limit(limit).execute()
        )
        return result.data

    def get_review(self, review_id: int):
        result = self.db.table("reviews").select("*").eq("id", review_id).limit(1).execute()
        return result.data[0] if result.data else None

    def find_my_review(self, user_id: str, kind: str, place_id: str):
        result = (
            self.db.table("reviews").select("*")
            .eq("user_id", user_id).eq("kind", kind).eq("place_id", place_id).limit(1).execute()
        )
        return result.data[0] if result.data else None

    def add_review(self, row: dict):
        return self.db.table("reviews").insert(row).execute().data[0]

    def update_my_review(self, user_id: str, review_id: int, fields: dict):
        result = (
            self.db.table("reviews").update({**fields, "updated_at": datetime.now(timezone.utc).isoformat()})
            .eq("id", review_id).eq("user_id", user_id).execute()
        )
        return result.data[0] if result.data else None

    def delete_my_review(self, user_id: str, review_id: int) -> bool:
        result = self.db.table("reviews").delete().eq("id", review_id).eq("user_id", user_id).execute()
        return bool(result.data)

    def add_review_report(self, review_id: int, user_id: str) -> int:
        """같은 사람이 또 신고하면 기본 키가 겹쳐 그대로 둡니다(ignore_duplicates)."""
        self.db.table("review_reports").upsert(
            {"review_id": review_id, "user_id": user_id}, ignore_duplicates=True
        ).execute()
        result = self.db.table("review_reports").select("user_id", count="exact").eq("review_id", review_id).execute()
        return result.count or 0

    def hide_review(self, review_id: int):
        self.db.table("reviews").update({"hidden": True}).eq("id", review_id).execute()


    # ---------- 이용 정지 · 관리자 (012_admin.sql) ----------
    def is_suspended(self, user_id: str) -> bool:
        result = self.db.table("profiles").select("suspended").eq("id", user_id).limit(1).execute()
        return bool(result.data and result.data[0]["suspended"])

    def admin_list_users(self, q: str | None, offset: int, size: int):
        query = self.db.table("admin_users").select("*", count="exact")
        if q:
            query = query.ilike("email", f"%{q}%")
        result = query.order("no", desc=True).range(offset, offset + size - 1).execute()
        return result.data, result.count or 0

    def set_suspended(self, user_id: str, suspended: bool):
        result = self.db.table("profiles").update({"suspended": suspended}).eq("id", user_id).execute()
        if not result.data:
            return None
        return self.db.table("admin_users").select("*").eq("id", user_id).limit(1).execute().data[0]

    def admin_list_places(self, table: str, q: str | None, hidden: bool | None, offset: int, size: int):
        """숨긴 곳까지 포함한 목록(이름 순). table 은 festivals 또는 local_places (services/admin.py 가 정함)."""
        query = self.db.table(table).select("*", count="exact")
        if q:
            query = query.ilike("name", f"%{q}%")
        if hidden is not None:
            query = query.eq("hidden", hidden)
        result = query.order("name").order("id").range(offset, offset + size - 1).execute()
        return result.data, result.count or 0

    def admin_get_place(self, table: str, place_id: str):
        result = self.db.table(table).select("*").eq("id", place_id).limit(1).execute()
        return result.data[0] if result.data else None

    def add_place(self, table: str, row: dict):
        return self.db.table(table).insert(row).execute().data[0]

    def update_place(self, table: str, place_id: str, fields: dict):
        fields = {**fields, "updated_at": datetime.now(timezone.utc).isoformat()}
        result = self.db.table(table).update(fields).eq("id", place_id).execute()
        return result.data[0] if result.data else None

    def admin_list_reviews(self, q: str | None, hidden: bool | None, offset: int, size: int):
        """신고 많은 순 → 최신 순. 숨긴 후기도 포함."""
        query = self.db.table("admin_reviews").select("*", count="exact")
        if q:
            query = query.ilike("body", f"%{q}%")
        if hidden is not None:
            query = query.eq("hidden", hidden)
        result = (
            query.order("report_count", desc=True).order("created_at", desc=True).order("id", desc=True)
            .range(offset, offset + size - 1).execute()
        )
        return result.data, result.count or 0

    def admin_get_review(self, review_id: int):
        result = self.db.table("admin_reviews").select("*").eq("id", review_id).limit(1).execute()
        return result.data[0] if result.data else None

    def set_review_hidden(self, review_id: int, hidden: bool) -> bool:
        result = self.db.table("reviews").update({"hidden": hidden}).eq("id", review_id).execute()
        return bool(result.data)

    def clear_review_reports(self, review_id: int):
        self.db.table("review_reports").delete().eq("review_id", review_id).execute()


def get_repo() -> SupabaseRepo:
    return SupabaseRepo(get_client())
