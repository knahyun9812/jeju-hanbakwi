import { describe, expect, it } from "vitest";
import { actionTitle, countResults, fieldRows, initialSelection, showValue, toApplyBody } from "./adminAi";
import type { AdminAiAction } from "./api";

const add: AdminAiAction = {
  op: "add", resource: "festivals", id: null, name: "해맞이 축제",
  fields: { name: "해맞이 축제", lat: 33.46, tags: ["새해", "일출"], indoor: false },
  before: null, check: ["lat"], error: null, reason: "",
};
const hide: AdminAiAction = {
  op: "hide", resource: "local", id: "oreum-1", name: "새별오름",
  fields: { hidden: true }, before: { hidden: false }, check: [], error: null, reason: "",
};
const broken: AdminAiAction = { ...hide, id: null, name: "없는 곳", fields: {}, before: null, error: "그런 곳을 찾지 못했어요." };

describe("showValue", () => {
  it.each([
    ["hidden", true, "숨김"],
    ["hidden", false, "보임"],
    ["indoor", true, "실내"],
    ["indoor", null, "(없음)"],
    ["tags", ["a", "b"], "a, b"],
    ["tags", [], "(없음)"],
    ["homepage", null, "(없음)"],
    ["lat", 33.5, "33.5"],
  ])("%s=%j → %s", (key, value, text) => {
    expect(showValue(key, value)).toBe(text);
  });
});

describe("fieldRows", () => {
  it("추가는 이전 값이 없고, AI 가 채운 좌표는 확인 필요", () => {
    const rows = fieldRows(add);
    expect(rows.map((r) => r.key)).toEqual(["name", "lat", "tags", "indoor"]);
    expect(rows[1]).toMatchObject({ before: null, after: "33.46", check: true });
    expect(rows[0].check).toBe(false);
  });

  it("숨기기는 보임 → 숨김", () => {
    expect(fieldRows(hide)).toEqual([{ key: "hidden", label: "보이기", before: "보임", after: "숨김", check: false }]);
  });
});

it("actionTitle", () => {
  expect(actionTitle(add)).toBe("추가 · 문화생활 · 해맞이 축제");
  expect(actionTitle({ ...hide, name: "" })).toBe("숨기기 · 특별한 제주");
});

it("initialSelection 은 오류 없는 줄만 고름", () => {
  expect(initialSelection([add, broken, hide])).toEqual([0, 2]);
});

it("toApplyBody 는 고른 줄 중 오류 없는 줄만, 순서대로", () => {
  expect(toApplyBody([add, broken, hide], [2, 1, 0, 9])).toEqual([
    { op: "add", resource: "festivals", id: null, fields: add.fields },
    { op: "hide", resource: "local", id: "oreum-1", fields: { hidden: true } },
  ]);
});

it("countResults", () => {
  const base = { op: "hide" as const, resource: "local" as const, id: "x", name: "x" };
  expect(countResults([{ ...base, ok: true, error: null }, { ...base, ok: false, error: "x" }])).toEqual({ ok: 1, failed: 1 });
});
