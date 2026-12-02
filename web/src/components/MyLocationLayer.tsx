"use client";

// 지도 위 "내 위치" 기능: 처음 열 때 제주 안이면 내 위치 주변으로 확대해 시작하고(핀이 덜 겹쳐 보기 좋게),
// 제주 밖 · 위치 거절이면 제주 전체 그대로 두고 이유를 한 줄로 알려 줍니다.
// 오른쪽 위 버튼: 「내 위치」(다시 찾아 이동) · 「제주 전체」(섬 전체로 돌아가기). FestivalMap 의 MapContainer 안에 넣습니다.
import L from "leaflet";
import { useEffect, useRef } from "react";
import { Marker, useMap } from "react-leaflet";
import { useMyLocation } from "@/hooks/useMyLocation";
import { LOCATION_TEXT } from "@/lib/brand";
import { JEJU_BOUNDS } from "@/lib/festivalMap";
import { startView, startViewMessage } from "@/lib/myLocation";

// 파란 점(globals.css 의 .map-me)
const ME_ICON = L.divIcon({ className: "", html: '<div class="map-me"></div>', iconSize: [18, 18], iconAnchor: [9, 9] });

const BUTTON = "rounded-pill border border-line bg-surface px-3 py-1.5 text-xs font-bold text-ink shadow-sm hover:bg-sand";

export function MyLocationLayer() {
  const map = useMap();
  const { location, locate } = useMyLocation();
  const view = startView(location);
  const message = startViewMessage(view);

  // 처음 위치를 알게 된 한 번만 옮깁니다. 그 뒤엔 사용자가 옮긴 화면을 건드리지 않습니다.
  const started = useRef(false);
  useEffect(() => {
    if (started.current || location === null) return;
    started.current = true;
    const first = startView(location);
    if (first.kind === "near") map.setView([first.lat, first.lng], first.zoom, { animate: false });
  }, [location, map]);

  // 버튼을 누르거나 끌 때 지도가 같이 움직이지 않게 합니다.
  const controls = useRef<HTMLDivElement>(null);
  useEffect(() => {
    if (!controls.current) return;
    L.DomEvent.disableClickPropagation(controls.current);
    L.DomEvent.disableScrollPropagation(controls.current);
  }, []);

  const goToMe = async () => {
    const next = startView(await locate());
    if (next.kind === "near") map.flyTo([next.lat, next.lng], next.zoom);
  };
  const goToAll = () => map.fitBounds(JEJU_BOUNDS, { padding: [12, 12] });

  return (
    <>
      {view.kind === "near" && (
        <Marker position={[view.lat, view.lng]} icon={ME_ICON} interactive={false} keyboard={false} zIndexOffset={500} title={LOCATION_TEXT.meMarker} />
      )}
      <div ref={controls} className="absolute right-2 top-2 z-[1000] flex gap-1.5">
        <button type="button" className={BUTTON} onClick={goToMe}>
          {LOCATION_TEXT.meButton}
        </button>
        <button type="button" className={BUTTON} onClick={goToAll}>
          {LOCATION_TEXT.allButton}
        </button>
      </div>
      {message && (
        <p role="status" className="absolute bottom-2 left-2 z-[1000] rounded-pill bg-surface/90 px-3 py-1 text-xs font-semibold text-ink shadow-sm">
          {message}
        </p>
      )}
    </>
  );
}
