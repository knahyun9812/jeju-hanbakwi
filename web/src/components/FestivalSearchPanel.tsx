// 세 칸으로 나뉜 알약 검색바: 어디로(지역) · 무엇을(축제 이름·즐길 거리) · 언제(달).
// 넓은 화면에선 한 줄, 좁은 화면에선 세로로 쌓입니다. 값은 받은 그대로 그리고 바뀌면 알려 주기만 합니다.
import { CalendarDays, MapPin, Search } from "lucide-react";
import { FESTIVAL_REGIONS, type FestivalRegion } from "@/lib/festivals";

type Props = {
  region: FestivalRegion;
  keyword: string;
  month: number | null;
  currentMonth: number | null; // null = 아직 이번 달을 모름(서버에서 그리는 중)
  onRegion: (region: FestivalRegion) => void;
  onKeyword: (keyword: string) => void;
  onMonth: (month: number | null) => void;
};

const MONTHS = Array.from({ length: 12 }, (_, i) => i + 1);
const cell = "flex min-w-0 flex-1 flex-col gap-0.5 px-5 py-2.5 md:rounded-pill md:hover:bg-sand";
const label = "flex items-center gap-1 text-xs font-bold";

export function FestivalSearchPanel(props: Props) {
  const thisMonthOn = props.currentMonth !== null && props.month === props.currentMonth;
  return (
    <form
      role="search"
      onSubmit={(event) => event.preventDefault()} // 입력하는 즉시 걸러지므로 새로고침만 막습니다.
      className="flex flex-col divide-y divide-line rounded-card border border-line bg-surface shadow-md md:flex-row md:items-center md:divide-x md:divide-y-0 md:rounded-pill md:py-1.5 md:pr-1.5"
    >
      <label className={cell}>
        <span className={label}>
          <MapPin size={14} aria-hidden="true" /> 어디로
        </span>
        <select
          value={props.region}
          onChange={(event) => props.onRegion(event.target.value as FestivalRegion)}
          className="bg-transparent text-sm text-muted outline-none"
        >
          {FESTIVAL_REGIONS.map((region) => (
            <option key={region} value={region}>
              {region === "전체" ? "제주 전체" : region}
            </option>
          ))}
        </select>
      </label>

      <label className={cell}>
        <span className={label}>
          <Search size={14} aria-hidden="true" /> 무엇을
        </span>
        <input
          type="search"
          value={props.keyword}
          onChange={(event) => props.onKeyword(event.target.value)}
          placeholder="방어, 캐릭터, 굿즈, 축제 이름…"
          className="min-w-0 bg-transparent text-sm outline-none placeholder:text-muted"
        />
      </label>

      <div className={`${cell} md:flex-row md:items-center md:justify-between md:gap-3`}>
        <label className="flex min-w-0 flex-col gap-0.5">
          <span className={label}>
            <CalendarDays size={14} aria-hidden="true" /> 언제
          </span>
          <select
            value={props.month ?? ""}
            onChange={(event) => props.onMonth(event.target.value ? Number(event.target.value) : null)}
            className="bg-transparent text-sm text-muted outline-none"
          >
            <option value="">모든 달</option>
            {MONTHS.map((m) => (
              <option key={m} value={m}>
                {m}월
              </option>
            ))}
          </select>
        </label>
        <button
          type="button"
          aria-pressed={thisMonthOn}
          disabled={props.currentMonth === null}
          onClick={() => props.onMonth(thisMonthOn ? null : props.currentMonth)}
          className={`mt-2 inline-flex shrink-0 items-center justify-center rounded-pill px-4 py-2 text-sm font-semibold transition-colors md:mt-0 ${
            thisMonthOn ? "bg-primary text-white hover:bg-primary-dark" : "border border-line text-ink hover:border-primary"
          }`}
        >
          이번 달 축제
        </button>
      </div>
    </form>
  );
}
