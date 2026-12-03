"use client";

// 특별한 제주 탭: 늘 그 자리에 있는 제주다운 곳(오일장 · 오름 · 해수욕장 · 올레길 · 향토음식 · 신화와 박물관).
// 맨 위 여섯 칸 고르개 → 지도 한 장 + 카드 목록. 칸은 다음 단계에서 하나씩 채웁니다.
import { SPECIAL_TEXT } from "@/lib/brand";

export default function SpecialJejuPage() {
  return (
    <div className="space-y-6">
      <header className="space-y-1 pt-2">
        <h1 className="text-2xl font-black md:text-3xl">{SPECIAL_TEXT.title}</h1>
        <p className="text-sm text-muted">{SPECIAL_TEXT.hint}</p>
      </header>
    </div>
  );
}
