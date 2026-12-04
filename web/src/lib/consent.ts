// 개인정보 수집 · 이용 동의 기록. 로그인 전에 한 번 받고, 이 브라우저(localStorage)에 버전과 날짜를 둡니다.
// 왜 버전을 두나: 받는 항목이 바뀌면 CONSENT_VERSION 을 올려, 예전 동의로 그냥 로그인되지 않고 다시 묻게 하려고요.
// 저장소를 읽고 쓰는 일은 hooks/useConsent.ts 가 하고, 여기는 화면 없이 테스트할 수 있는 순수 함수만 둡니다.

/** localStorage 에 쓰는 이름. 앱(shared_preferences)과 같은 이름 · 같은 JSON 모양을 씁니다. */
export const CONSENT_KEY = "jeju-moment:privacy-consent";

/** 처리방침(brand.ts 의 PRIVACY_TEXT) 시행일. 받는 항목을 바꾸면 함께 올립니다. */
export const CONSENT_VERSION = "2026-12-04";

/** 저장된 글 → 지금 버전에 동의했는지. 비었거나 깨졌거나 예전 버전이면 false */
export function hasConsent(raw: string | null): boolean {
  if (!raw) return false;
  try {
    const value: unknown = JSON.parse(raw);
    if (typeof value !== "object" || value === null) return false;
    return (value as Record<string, unknown>).version === CONSENT_VERSION;
  } catch {
    return false;
  }
}

/** 동의한 순간 저장할 글: {"version":"2026-12-04","agreedAt":"2026-12-04T01:23:45.000Z"} */
export function consentRecord(now: Date): string {
  return JSON.stringify({ version: CONSENT_VERSION, agreedAt: now.toISOString() });
}
