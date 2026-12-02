import { describe, expect, it } from "vitest";
import { isInJeju, NEAR_ZOOM, startView, startViewMessage } from "./myLocation";

describe("isInJeju", () => {
  it("제주시청 · 서귀포 · 우도는 안, 서울 · 완도는 밖", () => {
    expect(isInJeju(33.4996, 126.5312)).toBe(true);
    expect(isInJeju(33.2541, 126.5601)).toBe(true);
    expect(isInJeju(33.506, 126.953)).toBe(true);
    expect(isInJeju(37.5665, 126.978)).toBe(false);
    expect(isInJeju(34.311, 126.755)).toBe(false);
  });
});

describe("startView · startViewMessage", () => {
  it("제주 안이면 내 위치를 가운데로 확대", () => {
    const view = startView({ status: "found", lat: 33.4996, lng: 126.5312 });
    expect(view).toEqual({ kind: "near", lat: 33.4996, lng: 126.5312, zoom: NEAR_ZOOM });
    expect(startViewMessage(view)).toBe("내 위치 주변을 보여 드려요");
  });
  it("제주 밖 · 거절 · 못 찾음 · 묻는 중이면 제주 전체", () => {
    expect(startView({ status: "found", lat: 37.5665, lng: 126.978 })).toEqual({ kind: "all", reason: "outside" });
    expect(startView({ status: "denied" })).toEqual({ kind: "all", reason: "denied" });
    expect(startView({ status: "unavailable" })).toEqual({ kind: "all", reason: "unavailable" });
    expect(startView(null)).toEqual({ kind: "all", reason: "loading" });
  });
  it("제주 전체를 보여 주는 이유를 한 줄로 (묻는 중엔 말 없음)", () => {
    expect(startViewMessage({ kind: "all", reason: "outside" })).toContain("제주 밖");
    expect(startViewMessage({ kind: "all", reason: "denied" })).toContain("위치 권한");
    expect(startViewMessage({ kind: "all", reason: "loading" })).toBeNull();
  });
});
