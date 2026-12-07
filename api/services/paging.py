"""목록을 나눠 주는 공통 약속(docs/api.md 「목록을 나눠 받기」).

cursor 는 "다음 묶음의 시작 번호"입니다. 화면은 뜻을 풀지 않고 받은 next_cursor 를 그대로 다시 보냅니다.
다 줄 세운 목록을 받아 자르기만 하므로, 정렬이 늘 같아야(마지막에 id) 겹침 · 빠짐이 없습니다.
"""

DEFAULT_SIZE = 20
MAX_SIZE = 50


def next_cursor(cursor: int, size: int, total: int) -> int | None:
    """다음 묶음이 있으면 그 시작 번호, 마지막 묶음이면 None"""
    return cursor + size if cursor + size < total else None


def slice_page(items: list, cursor: int, size: int) -> dict:
    """이미 거르고 줄 세운 전체 목록 → 한 묶음"""
    return {
        "items": items[cursor:cursor + size],
        "next_cursor": next_cursor(cursor, size, len(items)),
        "total": len(items),
    }
