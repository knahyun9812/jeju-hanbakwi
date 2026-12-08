"use client";

// 머리줄 오른쪽 로그인 · 로그아웃 단추. 도움말 · 후기 안에만 있던 로그인을 어느 화면에서나 할 수 있게 합니다.
// 로그인 전에는 도움말 · 후기와 같은 개인정보 동의 창(ConsentDialog)을 먼저 띄우고, 한 번 동의했으면 바로 구글로 갑니다.
// 로그인 상태는 useLogin 이 Supabase 에서 받아, 여기서 로그인해도 도움말 · 후기에 바로 반영됩니다.
// Supabase 설정 값이 없으면(로그인 꺼짐) 단추를 아예 그리지 않습니다.
import { useState } from "react";
import { LogIn, LogOut } from "lucide-react";
import { useConsent } from "@/hooks/useConsent";
import { useLogin } from "@/hooks/useLogin";
import { maskedName } from "@/lib/account";
import { ACCOUNT_TEXT } from "@/lib/brand";
import { ConsentDialog } from "./ConsentDialog";

const pill = "flex items-center gap-1.5 whitespace-nowrap rounded-pill border px-3 py-1.5 text-xs font-bold sm:text-sm";

export function AccountButton() {
  const login = useLogin();
  const consent = useConsent();
  const [asking, setAsking] = useState(false);

  // 확인 중에는 비워 둡니다(로그인했는데 잠깐 「로그인」이 보였다 바뀌는 깜박임을 막으려고).
  if (!login.configured || login.checking) return null;

  if (login.token) {
    return (
      <div className="flex items-center gap-2">
        <span className="hidden text-sm font-bold text-muted sm:inline">{ACCOUNT_TEXT.hello(maskedName(login.email))}</span>
        <button type="button" onClick={login.signOut} className={`${pill} border-line bg-surface text-muted hover:text-ink`}>
          <LogOut size={14} aria-hidden="true" />
          {ACCOUNT_TEXT.logout}
        </button>
      </div>
    );
  }

  return (
    <div className="relative">
      <button
        type="button"
        aria-expanded={asking}
        onClick={() => (consent.agreed ? login.signIn() : setAsking(true))}
        className={`${pill} border-primary bg-primary text-white hover:bg-primary-dark`}
      >
        <LogIn size={14} aria-hidden="true" />
        {ACCOUNT_TEXT.login}
      </button>
      {asking && (
        // 동의 창은 단추 아래에 떠서, 보던 화면을 밀어내지 않습니다.
        <div className="absolute right-0 top-full z-50 mt-2 w-[min(20rem,calc(100vw-2rem))] shadow-lg">
          <ConsentDialog
            onCancel={() => setAsking(false)}
            onAgree={() => {
              consent.agree();
              setAsking(false);
              login.signIn();
            }}
          />
        </div>
      )}
    </div>
  );
}
