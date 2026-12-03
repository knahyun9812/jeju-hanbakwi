// Supabase 는 "구글 로그인"에만 씁니다(AGENTS.md). 데이터는 전부 API 서버를 거칩니다.
// 지금 웹에서 로그인이 필요한 곳은 도움말 AI 질문 하나뿐입니다.
import { createClient, type SupabaseClient } from "@supabase/supabase-js";

const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
const anonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;

/** 설정 값이 둘 다 있으면 true. 없으면 로그인만 꺼지고 나머지 화면은 그대로입니다. */
export const supabaseConfigured = Boolean(url && anonKey);

let client: SupabaseClient | null = null;

/** 브라우저에서만 부르세요. 설정이 비어 있으면 null. */
export function getSupabase(): SupabaseClient | null {
  if (!url || !anonKey) return null;
  if (!client) client = createClient(url, anonKey);
  return client;
}
