// 특별한 제주 지도: 고른 칸의 곳들을 칸 색 핀으로. 지도 그리기는 문화생활 지도(FestivalMapView)를 그대로 씁니다.
import { FestivalMapView } from "./FestivalMapView";
import type { LocalPlace } from "@/lib/api";
import { localPins } from "@/lib/localPlaces";

export function LocalMap({ places, today }: { places: LocalPlace[]; today: string | null }) {
  return (
    <div className="h-[320px] overflow-hidden rounded-card border border-line md:h-[440px]">
      <FestivalMapView pins={localPins(places, today)} className="h-full w-full" />
    </div>
  );
}
