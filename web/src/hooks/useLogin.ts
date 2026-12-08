"use client";

// 구글 로그인 상태(Supabase). 웹에서 로그인이 필요한 곳은 도움말 AI 질문 하나뿐이라 context 없이 훅으로 둡니다.
// Supabase 설정 값이 없으면 configured=false 로 로그인만 꺼지고 화면은 그대로입니다.
import { useCallback, useEffect, useState } from "react";
import type { Session } from "@supabase/supabase-js";
import { getSupabase, supabaseConfigured } from "@/lib/supabase";

export function useLogin() {
  const [session, setSession] = useState<Session | null>(null);
  // 설정이 없으면 확인할 세션도 없으므로 처음부터 false
  const [checking, setChecking] = useState(supabaseConfigured);

  useEffect(() => {
    const supabase = getSupabase();
    if (!supabase) return;
    // 처음 열 때의 세션(구글에서 돌아온 직후 주소의 토큰도 여기서 처리됩니다)
    supabase.auth
      .getSession()
      .then(({ data }) => setSession(data.session))
      .catch(() => {}) // Supabase 에 닿지 않으면 로그인 전으로 둡니다
      .finally(() => setChecking(false));
    // 로그인 · 로그아웃 · 토큰 갱신마다 알려 줍니다.
    const { data } = supabase.auth.onAuthStateChange((_event, next) => setSession(next));
    return () => data.subscription.unsubscribe();
  }, []);

  /** 로그인 뒤 보던 화면으로 돌아옵니다(Supabase 의 Redirect URLs 에 이 주소가 등록돼 있어야 함). */
  const signIn = useCallback(async () => {
    await getSupabase()?.auth.signInWithOAuth({ provider: "google", options: { redirectTo: window.location.href } });
  }, []);

  const signOut = useCallback(async () => {
    const supabase = getSupabase();
    if (!supabase) return;
    const { error } = await supabase.auth.signOut();
    // Supabase 에 닿지 못해도 이 기기의 로그인 정보는 지워, 로그아웃이 안 되는 일이 없게 합니다.
    if (error) await supabase.auth.signOut({ scope: "local" });
  }, []);

  return {
    configured: supabaseConfigured,
    checking,
    token: session?.access_token ?? null,
    email: session?.user.email ?? null, // 머리줄에 「앞 두 글자 + **」로만 보여 줍니다(lib/account.ts)
    signIn,
    signOut,
  };
}
