// 첫 화면: 인사 + 한 줄 소개 + 검색바 + 날씨 띠(이번 주말 · 비 오면 실내) → 제주 축제 · 팝업 지도(+ 팝업 안내) → 공식 정보 사이트 → 테마 칩 → 안내 카드
import { SearchBar } from "@/components/SearchBar";
import { WeatherStrip } from "@/components/WeatherStrip";
import { ThemeChips } from "@/components/ThemeChips";
import { FestivalMapSection } from "@/components/FestivalMapSection";
import { InfoSiteLinks } from "@/components/InfoSiteLinks";
import { PromoCard } from "@/components/PromoCard";
import { PartyPopper } from "lucide-react";
import { BRAND, FESTIVAL_TEXT } from "@/lib/brand";

const THEMES = ["바다", "오름", "숲", "폭포", "카페", "드라이브"];

export default function HomePage() {
  return (
    <div className="space-y-8">
      <section className="space-y-4 pt-2">
        <h1 className="text-3xl font-extrabold md:text-4xl">{BRAND.greeting}</h1>
        <p className="text-muted">{BRAND.description}</p>
        <SearchBar />
        <WeatherStrip />
      </section>

      <FestivalMapSection />
      <InfoSiteLinks />

      <section aria-label="테마" className="space-y-3">
        <h2 className="text-lg font-bold">테마로 찾기</h2>
        <ThemeChips themes={THEMES} />
      </section>

      <section aria-label="지역축제">
        <PromoCard
          href="/festivals"
          Icon={PartyPopper}
          title={FESTIVAL_TEXT.promoTitle}
          body={FESTIVAL_TEXT.promoBody}
          action={`${FESTIVAL_TEXT.nav} 보기`}
        />
      </section>
    </div>
  );
}
