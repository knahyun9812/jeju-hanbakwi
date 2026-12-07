// 관리자 AI 입력의 계산(화면 없이 테스트): 미리보기 줄 → 보여 줄 글, 고른 줄 → 적용 요청, 결과 세기.
import type { AdminAiAction, AdminAiResult } from "./api";
import { ADMIN_TEXT } from "./brand";

const t = ADMIN_TEXT.ai;
const f = ADMIN_TEXT.form;

/** 서버 칸 이름 → 입력 폼과 같은 이름표 */
const LABELS: Record<string, string> = {
  kind: f.kind, section: f.section, icon: f.icon, name: f.name, region: f.region, place: f.place, address: f.address,
  lat: f.lat, lng: f.lng, start_date: f.startDate, end_date: f.endDate, homepage: f.homepage, summary: f.summary,
  highlights: f.highlights, tags: f.tags, indoor: f.indoor, hidden: t.hiddenLabel,
};

export type FieldRow = { key: string; label: string; before: string | null; after: string; check: boolean };

/** 값 → 한 줄 글. 목록은 쉼표로, 빈 값은 (없음). */
export function showValue(key: string, value: unknown): string {
  if (key === "hidden") return t.hiddenValue(value);
  if (key === "indoor") return value === true ? "실내" : value === false ? "야외" : t.emptyValue;
  if (Array.isArray(value)) return value.length ? value.join(", ") : t.emptyValue;
  if (value === null || value === undefined || value === "") return t.emptyValue;
  return String(value);
}

/** 미리보기 한 줄의 칸들 → 표의 줄(이전 → 이후). 추가는 이전이 없습니다. */
export function fieldRows(action: AdminAiAction): FieldRow[] {
  return Object.entries(action.fields).map(([key, value]) => ({
    key,
    label: LABELS[key] ?? key,
    before: action.before && key in action.before ? showValue(key, action.before[key]) : null,
    after: showValue(key, value),
    check: action.check.includes(key),
  }));
}

/** 「추가 · 문화생활 · 성산 해맞이 축제」 */
export function actionTitle(action: AdminAiAction): string {
  return [t.ops[action.op], t.resources[action.resource], action.name].filter(Boolean).join(" · ");
}

/** 처음에 골라 둘 줄: 오류 없는 줄 모두 */
export function initialSelection(actions: AdminAiAction[]): number[] {
  return actions.flatMap((action, i) => (action.error ? [] : [i]));
}

/** 고른 줄 → 적용 요청 본문. 오류가 있는 줄은 고르더라도 빼고 보냅니다. */
export function toApplyBody(actions: AdminAiAction[], selected: number[]) {
  return selected
    .filter((i) => actions[i] && !actions[i].error)
    .sort((a, b) => a - b)
    .map((i) => ({ op: actions[i].op, resource: actions[i].resource, id: actions[i].id, fields: actions[i].fields }));
}

/** 적용 결과 → { 성공 수, 실패 수 } */
export function countResults(results: AdminAiResult[]): { ok: number; failed: number } {
  const ok = results.filter((r) => r.ok).length;
  return { ok, failed: results.length - ok };
}
