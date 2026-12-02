// 예전 주소 /festivals(문화생활 목록)는 이제 첫 화면(/)과 같습니다.
// 북마크 · 공유된 주소가 깨지지 않게 ?genre= · ?when= 같은 조건을 그대로 붙여 첫 화면으로 보냅니다.
// 상세 화면 /festivals/[id] 는 그대로 둡니다.
import { redirect } from "next/navigation";

type Props = { searchParams: Promise<Record<string, string | string[] | undefined>> };

export default async function OldFestivalsPage({ searchParams }: Props) {
  const query = new URLSearchParams();
  for (const [key, value] of Object.entries(await searchParams)) {
    if (typeof value === "string") query.set(key, value);
  }
  const rest = query.toString();
  redirect(rest ? `/?${rest}` : "/");
}
