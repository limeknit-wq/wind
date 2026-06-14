package com.appdoggaebi.megaliferootback.fc.domain.response;

import java.util.List;

/**
 * 사주풀이 결과 — 프론트 InsuranceReport.estimates.saju 와 1:1 매핑.
 *
 * <h3>Phase A 응답 스키마 (페이지 ① 종합운세)</h3>
 * <ul>
 *   <li>{@code pillars} — 4기둥 + 세운 (백엔드 deterministic 계산, AI 미생성)</li>
 *   <li>{@code overall} — 종합운세 본문 (한 단락)</li>
 *   <li>{@code fortunes} — 4구역(health/wealth/family/career) 한 줄씩</li>
 *   <li>{@code monthlyAlerts} — 월별 주의 시기 5행</li>
 *   <li>{@code coverageInsights} — 기존 호환용 (페이지 ① 에서는 미노출, Phase B/C 합류 시 사용)</li>
 * </ul>
 *
 * <p>기존 {@code saju.general/health/business/finance/love} 필드는 backward compat 유지 — Phase A 에서는 안 채움.
 */
public class SajuResult {

    /** 4기둥 + 세운 (deterministic, 백엔드 계산값) */
    private Pillars pillars;

    /** 종합운세 본문 (Phase A 신규) */
    private String overall;

    /** 4구역 운세 (Phase A 신규) */
    private Fortunes fortunes;

    /** 월별 주의 시기 (Phase A 신규) */
    private List<MonthlyAlert> monthlyAlerts;

    /** 5오행 100분위 + 해석 (Phase B 신규) */
    private FiveElements fiveElements;

    /** 음양 비율 + 해석 (Phase B 신규) */
    private YinYang yinYang;

    /** 오행 코칭 — 헤드라인/본문/권고 3행 (Phase B 신규) */
    private FiveElementCoaching fiveElementCoaching;

    /** 기존 5항목 — Phase A 에서는 미사용. Phase B/C/D 진행하며 채우거나 deprecate */
    private Saju saju;
    private List<SajuCoverageInsight> coverageInsights;
    private String generatedAt;
    private String modelUsed;

    public Pillars getPillars() { return pillars; }
    public void setPillars(Pillars pillars) { this.pillars = pillars; }

    public String getOverall() { return overall; }
    public void setOverall(String overall) { this.overall = overall; }

    public Fortunes getFortunes() { return fortunes; }
    public void setFortunes(Fortunes fortunes) { this.fortunes = fortunes; }

    public List<MonthlyAlert> getMonthlyAlerts() { return monthlyAlerts; }
    public void setMonthlyAlerts(List<MonthlyAlert> monthlyAlerts) { this.monthlyAlerts = monthlyAlerts; }

    public FiveElements getFiveElements() { return fiveElements; }
    public void setFiveElements(FiveElements fiveElements) { this.fiveElements = fiveElements; }

    public YinYang getYinYang() { return yinYang; }
    public void setYinYang(YinYang yinYang) { this.yinYang = yinYang; }

    public FiveElementCoaching getFiveElementCoaching() { return fiveElementCoaching; }
    public void setFiveElementCoaching(FiveElementCoaching fiveElementCoaching) { this.fiveElementCoaching = fiveElementCoaching; }

    public Saju getSaju() { return saju; }
    public void setSaju(Saju saju) { this.saju = saju; }

    public List<SajuCoverageInsight> getCoverageInsights() { return coverageInsights; }
    public void setCoverageInsights(List<SajuCoverageInsight> coverageInsights) { this.coverageInsights = coverageInsights; }

    public String getGeneratedAt() { return generatedAt; }
    public void setGeneratedAt(String generatedAt) { this.generatedAt = generatedAt; }

    public String getModelUsed() { return modelUsed; }
    public void setModelUsed(String modelUsed) { this.modelUsed = modelUsed; }

    /** 4기둥 + 세운. 시간 미입력 시 hourGanji 등 null. */
    public static class Pillars {
        private String yearGanji;        // "辛未"
        private String monthGanji;       // "癸巳"
        private String dayGanji;         // "甲子"
        private String hourGanji;        // null 가능 (시간 미입력)
        private String seunYear;         // "2026"
        private String seunGanji;        // "丙午"
        private String seunElementDesc;  // "火 旺"

        public String getYearGanji() { return yearGanji; }
        public void setYearGanji(String yearGanji) { this.yearGanji = yearGanji; }
        public String getMonthGanji() { return monthGanji; }
        public void setMonthGanji(String monthGanji) { this.monthGanji = monthGanji; }
        public String getDayGanji() { return dayGanji; }
        public void setDayGanji(String dayGanji) { this.dayGanji = dayGanji; }
        public String getHourGanji() { return hourGanji; }
        public void setHourGanji(String hourGanji) { this.hourGanji = hourGanji; }
        public String getSeunYear() { return seunYear; }
        public void setSeunYear(String seunYear) { this.seunYear = seunYear; }
        public String getSeunGanji() { return seunGanji; }
        public void setSeunGanji(String seunGanji) { this.seunGanji = seunGanji; }
        public String getSeunElementDesc() { return seunElementDesc; }
        public void setSeunElementDesc(String seunElementDesc) { this.seunElementDesc = seunElementDesc; }
    }

    /** 4구역 한 줄 운세 — 각 항목 2~3문장(120~200자). */
    public static class Fortunes {
        private String health;   // 건강 운
        private String wealth;   // 금전 운
        private String family;   // 가족 운
        private String career;   // 커리어 운

        public String getHealth() { return health; }
        public void setHealth(String health) { this.health = health; }
        public String getWealth() { return wealth; }
        public void setWealth(String wealth) { this.wealth = wealth; }
        public String getFamily() { return family; }
        public void setFamily(String family) { this.family = family; }
        public String getCareer() { return career; }
        public void setCareer(String career) { this.career = career; }
    }

    /** 월별 주의 시기 1행 — 월(YYYY.MM) / 기운(예: 火 旺) / 주의 포인트 */
    public static class MonthlyAlert {
        private String month;     // "2026.06"
        private String element;   // "火 旺", "水 始" 등
        private String point;     // 주의 포인트 한 문장

        public String getMonth() { return month; }
        public void setMonth(String month) { this.month = month; }
        public String getElement() { return element; }
        public void setElement(String element) { this.element = element; }
        public String getPoint() { return point; }
        public void setPoint(String point) { this.point = point; }
    }

    /** 5오행 100분위 + AI 해석 (Phase B 신규). 분위는 deterministic, 해석은 Gemini. */
    public static class FiveElements {
        private FiveElement wood;
        private FiveElement fire;
        private FiveElement earth;
        private FiveElement metal;
        private FiveElement water;

        public FiveElement getWood() { return wood; }
        public void setWood(FiveElement wood) { this.wood = wood; }
        public FiveElement getFire() { return fire; }
        public void setFire(FiveElement fire) { this.fire = fire; }
        public FiveElement getEarth() { return earth; }
        public void setEarth(FiveElement earth) { this.earth = earth; }
        public FiveElement getMetal() { return metal; }
        public void setMetal(FiveElement metal) { this.metal = metal; }
        public FiveElement getWater() { return water; }
        public void setWater(FiveElement water) { this.water = water; }
    }

    /** 5오행 1행 — 분위 + 해석. */
    public static class FiveElement {
        /** 0~100 분위 (deterministic). */
        private int percentile;
        /** AI 해석 1~2문장. */
        private String interpretation;

        public int getPercentile() { return percentile; }
        public void setPercentile(int percentile) { this.percentile = percentile; }
        public String getInterpretation() { return interpretation; }
        public void setInterpretation(String interpretation) { this.interpretation = interpretation; }
    }

    /** 음양 비율 + AI 해석. */
    public static class YinYang {
        /** 양 분위 (deterministic). 음 분위 = 100 - yangPercentile. */
        private int yangPercentile;
        private int yinPercentile;
        /** 양 기운 AI 해석 1문장. */
        private String yang;
        /** 음 기운 AI 해석 1문장. */
        private String yin;

        public int getYangPercentile() { return yangPercentile; }
        public void setYangPercentile(int yangPercentile) { this.yangPercentile = yangPercentile; }
        public int getYinPercentile() { return yinPercentile; }
        public void setYinPercentile(int yinPercentile) { this.yinPercentile = yinPercentile; }
        public String getYang() { return yang; }
        public void setYang(String yang) { this.yang = yang; }
        public String getYin() { return yin; }
        public void setYin(String yin) { this.yin = yin; }
    }

    /** 오행 코칭 — 헤드라인 + 본문 + 권고 3행. */
    public static class FiveElementCoaching {
        private String headline;
        private String body;
        private List<String> recommendations;

        public String getHeadline() { return headline; }
        public void setHeadline(String headline) { this.headline = headline; }
        public String getBody() { return body; }
        public void setBody(String body) { this.body = body; }
        public List<String> getRecommendations() { return recommendations; }
        public void setRecommendations(List<String> recommendations) { this.recommendations = recommendations; }
    }

    /** 기존 5항목 — Phase A 미사용 (backward compat). */
    public static class Saju {
        private String general;
        private String health;
        private String business;
        private String finance;
        private String love;

        public String getGeneral() { return general; }
        public void setGeneral(String general) { this.general = general; }
        public String getHealth() { return health; }
        public void setHealth(String health) { this.health = health; }
        public String getBusiness() { return business; }
        public void setBusiness(String business) { this.business = business; }
        public String getFinance() { return finance; }
        public void setFinance(String finance) { this.finance = finance; }
        public String getLove() { return love; }
        public void setLove(String love) { this.love = love; }
    }
}
