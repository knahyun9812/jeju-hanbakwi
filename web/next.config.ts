import type { NextConfig } from "next";

import { SECURITY_HEADERS } from "./src/lib/securityHeaders";

// 교재용으로 설정을 최소로 유지합니다.
const nextConfig: NextConfig = {
  // Tailwind CSS v4 를 Turbopack 에서 처리하는 설정 (create-next-app 이 만들어 준 그대로)
  turbopack: {
    rules: {
      "*.css": {
        loaders: ["@tailwindcss/turbopack"],
        as: "*.css",
      },
    },
  },
  // 모든 주소에 보안 헤더(값과 이유는 src/lib/securityHeaders.ts)
  async headers() {
    return [{ source: "/:path*", headers: SECURITY_HEADERS }];
  },
};

export default nextConfig;
