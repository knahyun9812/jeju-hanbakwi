// 홈 지도 바로 아래 "지금 열린 · 곧 열릴 팝업" 안내. 지금 열린 것과 한 달 안에 시작하는 팝업만 보여 줍니다.
// 홈이 너무 길어지지 않게 SHOW_COUNT 곳만 보이고, 나머지는 개수만 알려 목록 화면으로 보냅니다.
import Link from "next/link";
import { Store } from "lucide-react";
import { isOpenToday, type Festival } from "@/lib/festivals";
import { popupStatusText, upcomingPopups } from "@/lib/popups";
import { FESTIVAL_TEXT } from "@/lib/brand";

const SHOW_COUNT = 6;

export function PopupHighlights({ festivals, today }: { festivals: Festival[]; today: string | null }) {
  // 날짜를 아직 모르면(서버에서 그리는 중) 목록 대신 자리만 잡아 둡니다.
  const popups = today === null ? [] : upcomingPopups(festivals, today);

  return (
    <div className="space-y-3 pt-2">
      <h3 className="font-bold">{FESTIVAL_TEXT.popupHeading}</h3>

      {today === null ? (
        <p role="status" className="text-sm text-muted">
          날짜를 확인하는 중이에요...
        </p>
      ) : popups.length === 0 ? (
        <p className="rounded-card border border-dashed border-line bg-surface p-4 text-sm text-muted">
          {FESTIVAL_TEXT.popupEmpty}
        </p>
      ) : (
        <ul className="grid gap-3 sm:grid-cols-2">
          {popups.slice(0, SHOW_COUNT).map((popup) => {
            const status = popupStatusText(popup, today);
            const open = isOpenToday(popup, today); // 열린 곳은 감귤색, 곧 열릴 곳은 바다색
            return (
              <li key={popup.id} className="flex items-start gap-3 rounded-card border border-line bg-surface p-4">
                <span
                  className={`rounded-[8px] p-2 text-white ${open ? "bg-primary" : "bg-secondary"}`}
                  aria-hidden="true"
                >
                  <Store size={18} />
                </span>
                <div className="min-w-0 flex-1 space-y-0.5">
                  <p className={`text-xs font-bold ${open ? "text-primary" : "text-secondary"}`}>{status}</p>
                  <p className="truncate font-bold">{popup.name}</p>
                  <p className="text-sm text-muted">
                    {popup.region} · {popup.place}
                  </p>
                  <p className="line-clamp-2 text-sm">{popup.summary}</p>
                </div>
              </li>
            );
          })}
        </ul>
      )}

      <Link href="/festivals" className="inline-block text-sm font-semibold text-secondary underline">
        {popups.length > SHOW_COUNT ? `팝업 ${popups.length - SHOW_COUNT}곳 더 · 전체 보기` : "축제 · 팝업 전체 보기"}
      </Link>
    </div>
  );
}
