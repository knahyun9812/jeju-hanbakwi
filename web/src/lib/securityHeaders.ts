/**
 * 모든 페이지 응답에 붙이는 보안 헤더(next.config.ts 의 headers() 가 씁니다).
 * 브라우저에게 「이 사이트는 이렇게만 다뤄 달라」고 미리 알려 두는 방범창입니다.
 *
 * 스크립트 · 사진 출처까지 막는 엄격한 CSP 는 넣지 않았습니다. Next.js 의 인라인 스크립트,
 * 여러 사진 서버 · 지도 타일 · 구글 로그인을 하나하나 허락해야 해서, 빠뜨리면 화면이 깨지기 때문입니다.
 * 대신 깨질 걱정 없는 항목(다른 사이트 안에 넣기 · <base> · <object>)만 막습니다.
 */
export const SECURITY_HEADERS: { key: string; value: string }[] = [
  // 다른 사이트가 우리 화면을 <iframe> 안에 숨겨 넣고 버튼을 누르게 속이는 것(클릭재킹)을 막습니다.
  // frame-ancestors 는 요즘 브라우저, X-Frame-Options 는 오래된 브라우저용
  {
    key: "Content-Security-Policy",
    value: "frame-ancestors 'none'; base-uri 'self'; object-src 'none'",
  },
  { key: "X-Frame-Options", value: "DENY" },
  // 파일 종류를 브라우저가 멋대로 짐작하지 않게(글자 파일을 스크립트로 실행하는 일 막기)
  { key: "X-Content-Type-Options", value: "nosniff" },
  // 바깥 링크로 나갈 때 우리 주소의 경로 · 검색어는 보내지 않고 사이트 이름만
  { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
  // 위치는 「내 주변」 때문에 우리 사이트만, 카메라 · 마이크는 쓰지 않으니 모두 끔
  { key: "Permissions-Policy", value: "camera=(), microphone=(), geolocation=(self)" },
];
