"use client";

// 이 사람이 관리자인지 서버에 묻습니다(GET /admin/whoami). 화면은 결과에 따라 안내만 바꿀 뿐이고,
// 진짜로 막는 일은 서버가 합니다(관리자가 아니면 모든 /admin 주소가 403).
import { useCallback, useEffect, useState } from "react";
import { AdminError, adminWhoami } from "@/lib/api";
import { adminErrorText } from "@/lib/admin";

export type AccessStatus = "checking" | "ok" | "forbidden" | "login" | "error";

export function useAdminAccess(token: string | null) {
  // 받은 결과가 어느 토큰 · 몇 번째 시도의 것인지 함께 둡니다. 다르면 「확인 중」으로 봅니다.
  const [result, setResult] = useState<{ key: string; status: AccessStatus; email: string | null; message: string }>({
    key: "",
    status: "checking",
    email: null,
    message: "",
  });
  const [attempt, setAttempt] = useState(0);
  const key = `${token ?? ""}#${attempt}`;

  useEffect(() => {
    if (!token) return;
    const controller = new AbortController();
    adminWhoami(token, controller.signal)
      .then((me) => setResult({ key, status: "ok", email: me.email, message: "" }))
      .catch((reason: unknown) => {
        if (controller.signal.aborted) return;
        const status: AccessStatus =
          reason instanceof AdminError && reason.status === 403 ? "forbidden" : reason instanceof AdminError && reason.status === 401 ? "login" : "error";
        setResult({ key, status, email: null, message: adminErrorText(reason) });
      });
    return () => controller.abort();
  }, [token, key]);

  const retry = useCallback(() => setAttempt((n) => n + 1), []);
  const status: AccessStatus = !token ? "login" : result.key === key ? result.status : "checking";
  return { status, email: result.email, message: result.message, retry };
}
