/**
 * 머리줄에 보일 로그인한 사람 이름. 화면을 남이 볼 수도 있어 이메일 전체가 아니라
 * 서버의 후기 작성자 이름(api services/reviews.py author_name)과 같은 「앞 두 글자 + **」만 보입니다.
 */
export function maskedName(email: string | null | undefined): string {
  const name = (email ?? "").split("@")[0];
  return `${name.slice(0, 2) || "익명"}**`;
}
