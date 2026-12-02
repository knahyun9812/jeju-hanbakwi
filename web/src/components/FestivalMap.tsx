"use client";

// 제주 문화생활 지도(Leaflet + 직접 그린 제주도 그림). 브라우저에서만 동작하므로 FestivalMapView 를 통해 불러옵니다.
// 지도 타일(OpenStreetMap) 대신 JejuIllustration 을 위도 · 경도 범위에 펼쳐서, 핀은 그림 위 제자리에 꽂힙니다.
import "leaflet/dist/leaflet.css";
import L from "leaflet";
import Link from "next/link";
import { renderToStaticMarkup } from "react-dom/server";
import { useEffect } from "react";
import { MapContainer, Marker, Popup, SVGOverlay, useMap } from "react-leaflet";
import { FESTIVAL_ICONS } from "./festivalIcons";
import { JejuIllustration } from "./JejuIllustration";
import { ART_BOUNDS, ART_HEIGHT, ART_WIDTH, MAP_LABELS } from "@/lib/jejuArt";
import { JEJU_BOUNDS, JEJU_MAX_BOUNDS, MAP_MAX_ZOOM, type FestivalPin, type PinStatus } from "@/lib/festivalMap";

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

// 처음 보이는 크기(제주도 전체)보다 더 축소하지 못하게 합니다. 그래야 육지나 빈 바다가 보이지 않습니다.
// 화면 너비에 따라 "제주도 전체" 크기가 달라서, 지도가 그려진 뒤와 창 크기가 바뀔 때마다 다시 계산합니다.
function LockZoomToJeju() {
  const map = useMap();
  useEffect(() => {
    const lock = () => map.setMinZoom(map.getBoundsZoom(JEJU_BOUNDS, false, L.point(12, 12)));
    lock();
    map.on("resize", lock);
    return () => {
      map.off("resize", lock);
    };
  }, [map]);
  return null;
}

// 이름표(제주시 · 한라산 …). 그림 안 글자는 확대하면 같이 커지므로, 크기가 늘 같은 divIcon 으로 얹습니다.
const LABEL_ICONS = MAP_LABELS.map(({ text, at, size }) => ({
  text,
  at,
  icon: L.divIcon({ className: "", html: `<span class="map-label map-label--${size}">${text}</span>`, iconSize: [0, 0] }),
}));

const STATUS_TEXT: Record<PinStatus, string> = { now: "이번 달", soon: "다음 달", later: "" };

export default function FestivalMap({ pins, className = "" }: { pins: FestivalPin[]; className?: string }) {
  return (
    <MapContainer
      bounds={JEJU_BOUNDS}
      boundsOptions={{ padding: [12, 12] }}
      scrollWheelZoom={false} // 페이지를 내리다 지도가 확대되지 않게
      maxBounds={JEJU_MAX_BOUNDS} // 제주도 밖(육지)으로 끌고 나가지 못하게
      maxBoundsViscosity={1} // 테두리에서 고무줄처럼 늘어나지 않고 딱 멈춤
      maxZoom={MAP_MAX_ZOOM}
      attributionControl={false} // 지도 타일을 쓰지 않아 출처 글이 필요 없습니다
      className={`map-sea z-0 ${className}`}
    >
      <LockZoomToJeju />
      <SVGOverlay bounds={ART_BOUNDS} attributes={{ viewBox: `0 0 ${ART_WIDTH} ${ART_HEIGHT}`, preserveAspectRatio: "none" }}>
        <JejuIllustration />
      </SVGOverlay>
      {LABEL_ICONS.map(({ text, at, icon }) => (
        <Marker key={text} position={at} icon={icon} interactive={false} keyboard={false} zIndexOffset={-1000} />
      ))}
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
