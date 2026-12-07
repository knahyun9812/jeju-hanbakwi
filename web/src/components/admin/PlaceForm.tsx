// 여행지(문화생활 · 특별한 제주) 새로 등록 · 고치기 칸. 저장 전에 lib/admin.ts 로 먼저 검사하고,
// 서버가 거절하면 서버의 안내 문구를 그대로 보여 줍니다. 고치기는 달라진 칸만 보냅니다.
"use client";

import { useState } from "react";
import type { AdminFestival, AdminLocalPlace } from "@/lib/api";
import { changedFields, checkPlaceForm, emptyForm, formFromRow, formToBody, KIND_NAMES, LOCAL_ICON_KEYS, LOCAL_SECTION_KEYS, REGIONS, type PlaceForm as Form, type PlaceResource } from "@/lib/admin";
import { ADMIN_TEXT, SPECIAL_TEXT } from "@/lib/brand";
import { FESTIVAL_ICONS } from "@/components/festivalIcons";

type Props = {
  resource: PlaceResource;
  /** 고칠 줄. 없으면 새로 등록 */
  original: AdminFestival | AdminLocalPlace | null;
  /** 서버에 보냄. 실패하면 문구, 성공하면 null */
  onSave: (body: Record<string, unknown>) => Promise<string | null>;
  onClose: () => void;
};

const f = ADMIN_TEXT.form;
const inputClass = "w-full rounded-card border border-line bg-surface px-3 py-2 text-sm";

export function PlaceForm({ resource, original, onSave, onClose }: Props) {
  const [form, setForm] = useState<Form>(() => (original ? formFromRow(original) : emptyForm(resource)));
  const [message, setMessage] = useState("");
  const [saving, setSaving] = useState(false);
  const isFestival = resource === "festivals";

  function set<K extends keyof Form>(key: K, value: Form[K]) {
    setForm((prev) => ({ ...prev, [key]: value }));
  }

  async function submit(event: React.FormEvent) {
    event.preventDefault();
    const problem = checkPlaceForm(resource, form);
    if (problem) return setMessage(problem);
    let body = formToBody(resource, form);
    if (original) {
      body = changedFields(formToBody(resource, formFromRow(original)), body);
      if (Object.keys(body).length === 0) return setMessage(ADMIN_TEXT.errors.nothingChanged);
    }
    setSaving(true);
    setMessage("");
    const failed = await onSave(body);
    setSaving(false);
    if (failed) setMessage(failed);
    else onClose();
  }

  const typeOptions = isFestival
    ? Object.entries(KIND_NAMES)
    : LOCAL_SECTION_KEYS.map((key) => [key, SPECIAL_TEXT.sections[key]] as const);
  const iconOptions = isFestival ? Object.keys(FESTIVAL_ICONS) : [...LOCAL_ICON_KEYS];

  return (
    <form onSubmit={submit} noValidate className="space-y-4 rounded-card border border-primary bg-surface p-4" aria-label={original ? f.editTitle : f.addTitle}>
      <div className="flex items-center justify-between gap-2">
        <h2 className="text-lg font-bold">{original ? `${f.editTitle} — ${original.name}` : f.addTitle}</h2>
        <span className="text-xs text-muted">{f.required}</span>
      </div>

      <div className="grid gap-3 sm:grid-cols-2">
        <Field label={`${isFestival ? f.kind : f.section} *`}>
          <select className={inputClass} value={form.type} onChange={(e) => set("type", e.target.value)}>
            {typeOptions.map(([value, label]) => (
              <option key={value} value={value}>
                {label}
              </option>
            ))}
          </select>
        </Field>
        <Field label={`${f.icon} *`}>
          <select className={inputClass} value={form.icon} onChange={(e) => set("icon", e.target.value)}>
            {/* 예전 자료의 그림 이름이 목록에 없어도 그대로 보이게 */}
            {!iconOptions.includes(form.icon) && <option value={form.icon}>{form.icon}</option>}
            {iconOptions.map((icon) => (
              <option key={icon} value={icon}>
                {icon}
              </option>
            ))}
          </select>
        </Field>
        <Field label={`${f.name} *`}>
          <input className={inputClass} value={form.name} maxLength={100} onChange={(e) => set("name", e.target.value)} />
        </Field>
        <Field label={`${f.region} *`}>
          <select className={inputClass} value={form.region} onChange={(e) => set("region", e.target.value)}>
            {REGIONS.map((region) => (
              <option key={region}>{region}</option>
            ))}
          </select>
        </Field>
        <Field label={`${f.lat} *`}>
          <input className={inputClass} inputMode="decimal" value={form.lat} onChange={(e) => set("lat", e.target.value)} placeholder="33.4996" />
        </Field>
        <Field label={`${f.lng} *`}>
          <input className={inputClass} inputMode="decimal" value={form.lng} onChange={(e) => set("lng", e.target.value)} placeholder="126.5312" />
        </Field>
        {isFestival && (
          <>
            <Field label={`${f.startDate}${form.type === "space" ? "" : " *"}`}>
              <input type="date" className={inputClass} value={form.startDate} onChange={(e) => set("startDate", e.target.value)} />
            </Field>
            <Field label={`${f.endDate}${form.type === "space" ? "" : " *"}`}>
              <input type="date" className={inputClass} value={form.endDate} onChange={(e) => set("endDate", e.target.value)} />
            </Field>
            {form.type === "space" && <p className="text-xs text-muted sm:col-span-2">{f.noDatesHint}</p>}
          </>
        )}
        <Field label={isFestival ? f.place : f.address}>
          <input className={inputClass} value={form.where} onChange={(e) => set("where", e.target.value)} />
        </Field>
        <Field label={f.homepage}>
          <input className={inputClass} type="url" value={form.homepage} onChange={(e) => set("homepage", e.target.value)} placeholder="https://" />
        </Field>
        <Field label={f.summary} wide>
          <textarea className={inputClass} rows={3} value={form.summary} onChange={(e) => set("summary", e.target.value)} />
        </Field>
        {isFestival && (
          <Field label={f.highlights} wide>
            <input className={inputClass} value={form.highlights} onChange={(e) => set("highlights", e.target.value)} />
          </Field>
        )}
        <Field label={f.tags}>
          <input className={inputClass} value={form.tags} onChange={(e) => set("tags", e.target.value)} />
        </Field>
        {isFestival && (
          <Field label={f.indoor}>
            <select className={inputClass} value={form.indoor} onChange={(e) => set("indoor", e.target.value as Form["indoor"])}>
              {(["", "true", "false"] as const).map((value) => (
                <option key={value} value={value}>
                  {f.indoorOptions[value]}
                </option>
              ))}
            </select>
          </Field>
        )}
      </div>

      {message && (
        <p role="alert" className="text-sm font-semibold text-primary">
          {message}
        </p>
      )}
      <div className="flex justify-end gap-2">
        <button type="button" onClick={onClose} className="rounded-pill border border-line px-4 py-2 text-sm font-semibold">
          {f.cancel}
        </button>
        <button type="submit" disabled={saving} className="rounded-pill bg-primary px-5 py-2 text-sm font-semibold text-white hover:bg-primary-dark disabled:opacity-60">
          {saving ? f.saving : f.save}
        </button>
      </div>
    </form>
  );
}

function Field({ label, wide, children }: { label: string; wide?: boolean; children: React.ReactNode }) {
  return (
    <label className={`block space-y-1 text-sm ${wide ? "sm:col-span-2" : ""}`}>
      <span className="font-semibold">{label}</span>
      {children}
    </label>
  );
}
