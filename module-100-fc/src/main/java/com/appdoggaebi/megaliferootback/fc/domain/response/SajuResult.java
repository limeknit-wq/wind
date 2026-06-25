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

    /** 토정비결 (Phase C 신규). 본괘 번호/이름은 deterministic+AI. 본괘 풀이/12개월/종합 코멘트는 AI. */
    private Tojeong tojeong;

    /** 사자성어 7 + 음양오행 3-column 요약 (Phase D 신규). */
    private IdiomsAndYinyang idiomsAndYinyang;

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

    public Tojeong getTojeong() { return tojeong; }
    public void setTojeong(Tojeong tojeong) { this.tojeong = tojeong; }

    public IdiomsAndYinyang getIdiomsAndYinyang() { return idiomsAndYinyang; }
    public void setIdiomsAndYinyang(IdiomsAndYinyang idiomsAndYinyang) { this.idiomsAndYinyang = idiomsAndYinyang; }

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
        private String love;     // 연애/결혼 운

        public String getHealth() { return health; }
        public void setHealth(String health) { this.health = health; }
        public String getWealth() { return wealth; }
        public void setWealth(String wealth) { this.wealth = wealth; }
        public String getFamily() { return family; }
        public void setFamily(String family) { this.family = family; }
        public String getCareer() { return career; }
        public void setCareer(String career) { this.career = career; }
        public String getLove() { return love; }
        public void setLove(String love) { this.love = love; }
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

    /** 토정비결 — 본괘 + 본괘 풀이 + 12개월 + 종합 코멘트. */
    public static class Tojeong {
        /** 본괘 정보 — 번호/이름/한 줄 요약/길흉. */
        private MainGwa mainGwa;
        /** 본괘 풀이 본문 (3~5문장). */
        private String mainGwaInterpretation;
        /** 12개월 운세 (월/사자성어/풀이/길흉 라벨). */
        private List<MonthlyTojeong> monthlyTojeong;
        /** 종합 코멘트 (2~3문장). */
        private String overallComment;

        public MainGwa getMainGwa() { return mainGwa; }
        public void setMainGwa(MainGwa mainGwa) { this.mainGwa = mainGwa; }
        public String getMainGwaInterpretation() { return mainGwaInterpretation; }
        public void setMainGwaInterpretation(String mainGwaInterpretation) { this.mainGwaInterpretation = mainGwaInterpretation; }
        public List<MonthlyTojeong> getMonthlyTojeong() { return monthlyTojeong; }
        public void setMonthlyTojeong(List<MonthlyTojeong> monthlyTojeong) { this.monthlyTojeong = monthlyTojeong; }
        public String getOverallComment() { return overallComment; }
        public void setOverallComment(String overallComment) { this.overallComment = overallComment; }
    }

    /** 본괘 정보. */
    public static class MainGwa {
        /** 본괘 번호 (예: 351). deterministic. */
        private int number;
        /** 한자명 (예: 水雷屯). AI. */
        private String hanja;
        /** 한글명 (예: 수뢰둔). AI. */
        private String hangul;
        /** 한 줄 요약 (예: "싹이 트되, 뿌리를 깊이 내리는 해"). AI. */
        private String oneLineSummary;
        /** 길흉 종합 (예: "선난후이 — 먼저 어렵고 나중 쉬움"). AI. */
        private String fortuneSummary;

        public int getNumber() { return number; }
        public void setNumber(int number) { this.number = number; }
        public String getHanja() { return hanja; }
        public void setHanja(String hanja) { this.hanja = hanja; }
        public String getHangul() { return hangul; }
        public void setHangul(String hangul) { this.hangul = hangul; }
        public String getOneLineSummary() { return oneLineSummary; }
        public void setOneLineSummary(String oneLineSummary) { this.oneLineSummary = oneLineSummary; }
        public String getFortuneSummary() { return fortuneSummary; }
        public void setFortuneSummary(String fortuneSummary) { this.fortuneSummary = fortuneSummary; }
    }

    /** 12개월 운세 1행. */
    public static class MonthlyTojeong {
        /** 월 (1~12). */
        private int month;
        /** 사자성어 한자 (예: 春信初動). */
        private String idiomHanja;
        /** 사자성어 한글 (예: 춘신초동). */
        private String idiomHangul;
        /** 풀이 1~2문장. */
        private String interpretation;
        /** 길흉 라벨 — 평길/길/주의/긴급. */
        private String fortune;

        public int getMonth() { return month; }
        public void setMonth(int month) { this.month = month; }
        public String getIdiomHanja() { return idiomHanja; }
        public void setIdiomHanja(String idiomHanja) { this.idiomHanja = idiomHanja; }
        public String getIdiomHangul() { return idiomHangul; }
        public void setIdiomHangul(String idiomHangul) { this.idiomHangul = idiomHangul; }
        public String getInterpretation() { return interpretation; }
        public void setInterpretation(String interpretation) { this.interpretation = interpretation; }
        public String getFortune() { return fortune; }
        public void setFortune(String fortune) { this.fortune = fortune; }
    }

    /** 사자성어 7 + 음양오행 3-column 요약 (Phase D). */
    public static class IdiomsAndYinyang {
        /** 사자성어 7개 — 일간 기반 자동 매칭. */
        private List<Idiom> idioms;
        /** 일간(日干) 카드: 큰 나무·리더형 같은 일간 핵심 키워드 + 한 줄 성격. */
        private SummaryCard ilgan;
        /** 사주 균형 카드: 강한 오행 + 약한 오행 키워드 + 한 줄 균형 평. */
        private SummaryCard balance;
        /** 희신(喜神) 카드: 보강해야 할 오행 + 한 줄 보강 권고. */
        private SummaryCard heesin;

        public List<Idiom> getIdioms() { return idioms; }
        public void setIdioms(List<Idiom> idioms) { this.idioms = idioms; }
        public SummaryCard getIlgan() { return ilgan; }
        public void setIlgan(SummaryCard ilgan) { this.ilgan = ilgan; }
        public SummaryCard getBalance() { return balance; }
        public void setBalance(SummaryCard balance) { this.balance = balance; }
        public SummaryCard getHeesin() { return heesin; }
        public void setHeesin(SummaryCard heesin) { this.heesin = heesin; }
    }

    /** 사자성어 1행. */
    public static class Idiom {
        /** 1~7 번호. */
        private int number;
        /** 한자 4자 (예: 一以貫之). */
        private String hanja;
        /** 한글 (예: 일이관지). */
        private String hangul;
        /** 뜻 (예: "한 가지 이치로 만물을 꿰뚫는다"). */
        private String meaning;
        /** 고객 적용 설명 — 일간 특성 + 보장/생활 연결 2~3문장. */
        private String application;

        public int getNumber() { return number; }
        public void setNumber(int number) { this.number = number; }
        public String getHanja() { return hanja; }
        public void setHanja(String hanja) { this.hanja = hanja; }
        public String getHangul() { return hangul; }
        public void setHangul(String hangul) { this.hangul = hangul; }
        public String getMeaning() { return meaning; }
        public void setMeaning(String meaning) { this.meaning = meaning; }
        public String getApplication() { return application; }
        public void setApplication(String application) { this.application = application; }
    }

    /** 음양오행 3-card 요약 — 일간/사주균형/희신 공통 구조. */
    public static class SummaryCard {
        /** 헤드라인 (예: "甲木", "水 旺 / 土 弱", "土 · 火"). */
        private String headline;
        /** 부제 (예: "큰 나무 · 리더형 신중한 성향"). */
        private String subtitle;
        /** 한 줄 설명 (예: "지혜는 풍부, 안정 보강 필요"). */
        private String description;

        public String getHeadline() { return headline; }
        public void setHeadline(String headline) { this.headline = headline; }
        public String getSubtitle() { return subtitle; }
        public void setSubtitle(String subtitle) { this.subtitle = subtitle; }
        public String getDescription() { return description; }
        public void setDescription(String description) { this.description = description; }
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
