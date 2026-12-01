"use client";

// 제주 축제 지도(Leaflet + OpenStreetMap). 브라우저에서만 동작하므로 FestivalMapView 를 통해 불러옵니다.
import "leaflet/dist/leaflet.css";
import L from "leaflet";
import Link from "next/link";
import { renderToStaticMarkup } from "react-dom/server";
import { MapContainer, Marker, Popup, TileLayer } from "react-leaflet";
import { FESTIVAL_ICONS } from "./festivalIcons";
import { JEJU_BOUNDS, type FestivalPin, type PinStatus } from "@/lib/festivalMap";

const TAIL = 7; // 핀 아래 뾰족한 꼬리 높이(px). globals.css 의 .map-pin::after 와 맞춥니다.

// Leaflet 핀은 HTML 글자로 넘겨야 해서, 아이콘(React 컴포넌트)을 SVG 글자로 바꿔 넣습니다.
// 모양: 축제 = 동그라미, 날짜가 정해진 팝업 · 전시 · 공연 = 둥근 네모(간판). 색: 열리는 시기(.festival-pin--now 등, globals.css).
function pinIcon(pin: FestivalPin) {
  const size = pin.status === "now" ? 38 : 30; // 이번 달에 열리는 곳은 크게
  const Icon = FESTIVAL_ICONS[pin.icon];
  const svg = renderToStaticMarkup(<Icon size={Math.round(size * 0.55)} strokeWidth={2.2} aria-hidden="true" />);
  const shape = pin.shape === "square" ? "map-pin--popup" : "map-pin--festival";
  return L.divIcon({
    className: "", // Leaflet 기본 클래스(흰 네모)를 없앱니다
    html: `<div class="map-pin ${shape} festival-pin--${pin.status}" style="width:${size}px;height:${size}px">${svg}</div>`,
    iconSize: [size, size + TAIL],
    iconAnchor: [size / 2, size + TAIL], // 꼬리 끝이 좌표를 가리키도록
    popupAnchor: [0, -(size + TAIL)],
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
        <Marker key={pin.id} position={[pin.lat, pin.lng]} icon={pinIcon(pin)} title={pin.name}>
          <Popup>
            {pin.label && <span className="text-xs font-bold text-secondary">{pin.label}</span>}
            {pin.label && <br />}
            <strong>{pin.name}</strong>
            <br />
            {pin.place}
            <br />
            {pin.period}
            {STATUS_TEXT[pin.status] && ` · ${STATUS_TEXT[pin.status]} 열려요`}
            {pin.links.map((link) => (
              <span key={link.href}>
                <br />
                <Link href={link.href} className="text-secondary underline">
                  {link.label}
                </Link>
              </span>
            ))}
          </Popup>
        </Marker>
      ))}
    </MapContainer>
  );
}
