// 세 칸으로 나뉜 알약 검색바: 어디로(지역) · 무엇을(먹거리·시장 이름) · 언제(오늘 장날).
// 넓은 화면에선 한 줄, 좁은 화면에선 세로로 쌓입니다. 값은 받은 그대로 그리고 바뀌면 알려 주기만 합니다.
import { CalendarDays, MapPin, Search } from "lucide-react";
import { REGIONS, type RegionFilter } from "@/lib/markets";

type Props = {
  region: RegionFilter;
  keyword: string;
  openTodayOnly: boolean;
  today: number | null; // null = 아직 날짜를 모름(서버에서 그리는 중)
  onRegion: (region: RegionFilter) => void;
  onKeyword: (keyword: string) => void;
  onToggleToday: () => void;
};

const cell = "flex min-w-0 flex-1 flex-col gap-0.5 px-5 py-2.5 md:rounded-pill md:hover:bg-sand";
const label = "flex items-center gap-1 text-xs font-bold";

export function MarketSearchPanel(props: Props) {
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
          onChange={(event) => props.onRegion(event.target.value as RegionFilter)}
          className="bg-transparent text-sm text-muted outline-none"
        >
          {REGIONS.map((region) => (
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
          placeholder="빙떡, 귤, 시장 이름…"
          className="min-w-0 bg-transparent text-sm outline-none placeholder:text-muted"
        />
      </label>

      <div className={`${cell} md:flex-row md:items-center md:justify-between`}>
        <div className="flex flex-col gap-0.5">
          <span className={label}>
            <CalendarDays size={14} aria-hidden="true" /> 언제
          </span>
          <span className="text-sm text-muted">
            {props.today === null ? "날짜 확인 중…" : `오늘은 ${props.today}일`}
          </span>
        </div>
        <button
          type="button"
          aria-pressed={props.openTodayOnly}
          disabled={props.today === null}
          onClick={props.onToggleToday}
          className={`mt-2 inline-flex items-center justify-center gap-1.5 rounded-pill px-4 py-2 text-sm font-semibold transition-colors md:mt-0 ${
            props.openTodayOnly ? "bg-primary text-white hover:bg-primary-dark" : "border border-line text-ink hover:border-primary"
          }`}
        >
          오늘 장 서는 곳
        </button>
      </div>
    </form>
  );
}
