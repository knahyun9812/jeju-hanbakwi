"use client";

// 제주 축제 지도(Leaflet + OpenStreetMap). 브라우저에서만 동작하므로 FestivalMapView 를 통해 불러옵니다.
import "leaflet/dist/leaflet.css";
import L from "leaflet";
import Link from "next/link";
import { MapContainer, Marker, Popup, TileLayer } from "react-leaflet";
import { JEJU_BOUNDS, type FestivalPin, type PinStatus } from "@/lib/festivalMap";

// Leaflet 기본 핀 이미지는 번들러에서 경로가 깨지기 쉬워서, CSS 로 그린 핀(divIcon)을 씁니다.
// 색은 globals.css 의 .festival-pin--시기 에서 정합니다.
function pinIcon(status: PinStatus) {
  const size = status === "now" ? 32 : 24; // 이번 달 축제는 크게
  return L.divIcon({
    className: "", // Leaflet 기본 클래스(흰 네모)를 없앱니다
    html: `<div class="festival-pin festival-pin--${status}" style="width:${size}px;height:${size}px"></div>`,
    iconSize: [size, size],
    iconAnchor: [size / 2, size], // 핀 끝이 좌표를 가리키도록
    popupAnchor: [0, -size],
  });
}

const STATUS_TEXT: Record<PinStatus, string> = { now: "이번 달", soon: "다음 달", later: "" };

export default function FestivalMap({ pins, className = "" }: { pins: FestivalPin[]; className?: string }) {
  return (
    <MapContainer
      bounds={JEJU_BOUNDS}
      boundsOptions={{ padding: [12, 12] }}
      scrollWheelZoom={false} // 페이지를 내리다 지도가 확대되지 않게
      className={`z-0 ${className}`}
    >
      <TileLayer
        attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
        url="https://tile.openstreetmap.org/{z}/{x}/{y}.png"
      />
      {pins.map((pin) => (
        <Marker key={pin.id} position={[pin.lat, pin.lng]} icon={pinIcon(pin.status)} title={pin.name}>
          <Popup>
            <strong>{pin.name}</strong>
            <br />
            {pin.place}
            <br />
            {pin.months}
            {STATUS_TEXT[pin.status] && ` · ${STATUS_TEXT[pin.status]} 열려요`}
            <br />
            <Link href="/festivals" className="text-secondary underline">
              축제 목록에서 보기
            </Link>
          </Popup>
        </Marker>
      ))}
    </MapContainer>
  );
}
