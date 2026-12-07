"""주소(라우터)들이 함께 쓰는 "주입할 것"들. (의존성 주입)

FastAPI 의 Depends(...) 에 넣는 함수입니다. 주소는 "무엇이 필요한지"만 적고,
실제로 무엇을 줄지는 여기서 정합니다. 그래서 테스트에서는 가짜로 바꿔 끼울 수 있습니다.

  DB  → repo.get_repo

앞으로 주소들이 함께 쓸 것이 생기면 여기에 함수를 더합니다.
"""

from fastapi import Query

from services.paging import DEFAULT_SIZE, MAX_SIZE

# 목록 주소가 함께 받는 나눠 받기 값(docs/api.md 「목록을 나눠 받기」). 벗어나면 FastAPI 가 422 로 거절합니다.
CURSOR = Query(default=0, ge=0, description="다음 묶음의 시작 번호. 처음에는 보내지 않고, 응답의 next_cursor 를 그대로 보냄")
SIZE = Query(default=DEFAULT_SIZE, ge=1, le=MAX_SIZE, description="한 묶음의 개수(1~50)")
