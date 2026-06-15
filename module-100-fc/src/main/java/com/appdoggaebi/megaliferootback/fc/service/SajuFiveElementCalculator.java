package com.appdoggaebi.megaliferootback.fc.service;

import org.springframework.stereotype.Component;

import java.util.LinkedHashMap;
import java.util.Map;

/**
 * 사주 오행/음양 100분위 산출기 (Phase B).
 *
 * <h3>알고리즘</h3>
 * <ul>
 *   <li>4기둥의 8자리(연간/연지/월간/월지/일간/일지/시간/시지) 각각에 자리 가중치를 둠.</li>
 *   <li>일간(3) · 월지(3): 본인 + 월령 강조</li>
 *   <li>일지(2) · 월간(2): 보조 핵심</li>
 *   <li>연간/연지/시간/시지 각 1</li>
 *   <li>시주 미입력 시 시간/시지 가중치 0 — 총 가중치 14 → 12 로 감소</li>
 *   <li>각 오행 점수(0~5 정도) → 백분위 = 25 + score × 12.5 (clamp 25~95)</li>
 *   <li>음양: 같은 가중치 합 → 양/음 비율 (합 100)</li>
 * </ul>
 *
 * <h3>제한</h3>
 * <ul>
 *   <li>통근/투간/합충 등 명리학 정통 통변 룰 미반영 — Phase B 한정 단순 산출.</li>
 *   <li>PDF 김종완 케이스에서 火가 PDF 40 vs 내 계산 62 정도 차이.
 *       AI 해석이 카테고리 보정 가능. Phase C+ 에서 명리학 룰 확장 검토.</li>
 * </ul>
 */
@Component
public class SajuFiveElementCalculator {

    /** 천간 → 오행 (목/화/토/금/수). */
    private static final Map<String, String> STEM_ELEMENT = Map.ofEntries(
            Map.entry("甲", "목"), Map.entry("乙", "목"),
            Map.entry("丙", "화"), Map.entry("丁", "화"),
            Map.entry("戊", "토"), Map.entry("己", "토"),
            Map.entry("庚", "금"), Map.entry("辛", "금"),
            Map.entry("壬", "수"), Map.entry("癸", "수")
    );

    /** 지지 → 오행 (지장간 본기). */
    private static final Map<String, String> BRANCH_ELEMENT = Map.ofEntries(
            Map.entry("子", "수"), Map.entry("丑", "토"),
            Map.entry("寅", "목"), Map.entry("卯", "목"),
            Map.entry("辰", "토"), Map.entry("巳", "화"),
            Map.entry("午", "화"), Map.entry("未", "토"),
            Map.entry("申", "금"), Map.entry("酉", "금"),
            Map.entry("戌", "토"), Map.entry("亥", "수")
    );

    /** 천간 음양 (양=+1, 음=-1). 甲丙戊庚壬 = 양 / 乙丁己辛癸 = 음. */
    private static final Map<String, Integer> STEM_YINYANG = Map.ofEntries(
            Map.entry("甲", +1), Map.entry("乙", -1),
            Map.entry("丙", +1), Map.entry("丁", -1),
            Map.entry("戊", +1), Map.entry("己", -1),
            Map.entry("庚", +1), Map.entry("辛", -1),
            Map.entry("壬", +1), Map.entry("癸", -1)
    );

    /** 지지 음양. 子寅辰午申戌 = 양 / 丑卯巳未酉亥 = 음. */
    private static final Map<String, Integer> BRANCH_YINYANG = Map.ofEntries(
            Map.entry("子", +1), Map.entry("丑", -1),
            Map.entry("寅", +1), Map.entry("卯", -1),
            Map.entry("辰", +1), Map.entry("巳", -1),
            Map.entry("午", +1), Map.entry("未", -1),
            Map.entry("申", +1), Map.entry("酉", -1),
            Map.entry("戌", +1), Map.entry("亥", -1)
    );

    /** 자리 가중치 — 일간/월지 가장 큼. */
    private static final int W_YEAR_STEM   = 1;
    private static final int W_YEAR_BRANCH = 1;
    private static final int W_MONTH_STEM  = 2;
    private static final int W_MONTH_BRANCH = 3;
    private static final int W_DAY_STEM    = 3;
    private static final int W_DAY_BRANCH  = 2;
    private static final int W_HOUR_STEM   = 1;
    private static final int W_HOUR_BRANCH = 1;

    // ── public API ─────────────────────────────────────────────

    /** 오행/음양 100분위 산출 결과. */
    public record Distribution(
            /** 5오행 0~100 분위 — 키 순서: 목/화/토/금/수 */
            Map<String, Integer> elementPercentiles,
            /** 양 분위 (0~100). 음 분위 = 100 - 양 분위. */
            int yangPercentile,
            int yinPercentile,
            /** 일간 오행 (목/화/토/금/수). 가장 약한 오행 보조용. */
            String dayElement,
            /** 가장 강한 오행 (분위 max). */
            String strongest,
            /** 가장 약한 오행 (분위 min). */
            String weakest
    ) {}

    /**
     * @param pillars {@link SajuPillarCalculator#calculate} 결과
     */
    public Distribution calculate(SajuPillarCalculator.Pillars pillars) {
        if (pillars == null) throw new IllegalArgumentException("pillars 필수");

        // 오행 점수 — 일관된 순서 유지 (Linked)
        Map<String, Integer> score = new LinkedHashMap<>();
        score.put("목", 0); score.put("화", 0); score.put("토", 0); score.put("금", 0); score.put("수", 0);

        addElementScore(score, pillars.yearStem(),   W_YEAR_STEM,   true);
        addElementScore(score, pillars.yearBranch(), W_YEAR_BRANCH, false);
        addElementScore(score, pillars.monthStem(),  W_MONTH_STEM,  true);
        addElementScore(score, pillars.monthBranch(),W_MONTH_BRANCH,false);
        addElementScore(score, pillars.dayStem(),    W_DAY_STEM,    true);
        addElementScore(score, pillars.dayBranch(),  W_DAY_BRANCH,  false);
        // 시주 미입력 시 가산 없음
        if (pillars.hourStem() != null)   addElementScore(score, pillars.hourStem(),   W_HOUR_STEM,   true);
        if (pillars.hourBranch() != null) addElementScore(score, pillars.hourBranch(), W_HOUR_BRANCH, false);

        // 점수 → 100분위 매핑 (25 + score * 12.5, clamp 25~95)
        Map<String, Integer> percentiles = new LinkedHashMap<>();
        String strongest = "목", weakest = "목";
        int max = -1, min = 100;
        for (var e : score.entrySet()) {
            int p = Math.max(25, Math.min(95, (int) Math.round(25 + e.getValue() * 12.5)));
            percentiles.put(e.getKey(), p);
            if (p > max) { max = p; strongest = e.getKey(); }
            if (p < min) { min = p; weakest = e.getKey(); }
        }

        // 음양 점수
        int yang = 0, yin = 0;
        yang += yangOfStem(pillars.yearStem())   * W_YEAR_STEM;
        yin  += yinOfStem(pillars.yearStem())    * W_YEAR_STEM;
        yang += yangOfBranch(pillars.yearBranch())  * W_YEAR_BRANCH;
        yin  += yinOfBranch(pillars.yearBranch())   * W_YEAR_BRANCH;
        yang += yangOfStem(pillars.monthStem())  * W_MONTH_STEM;
        yin  += yinOfStem(pillars.monthStem())   * W_MONTH_STEM;
        yang += yangOfBranch(pillars.monthBranch()) * W_MONTH_BRANCH;
        yin  += yinOfBranch(pillars.monthBranch())  * W_MONTH_BRANCH;
        yang += yangOfStem(pillars.dayStem())    * W_DAY_STEM;
        yin  += yinOfStem(pillars.dayStem())     * W_DAY_STEM;
        yang += yangOfBranch(pillars.dayBranch())   * W_DAY_BRANCH;
        yin  += yinOfBranch(pillars.dayBranch())    * W_DAY_BRANCH;
        if (pillars.hourStem() != null) {
            yang += yangOfStem(pillars.hourStem()) * W_HOUR_STEM;
            yin  += yinOfStem(pillars.hourStem())  * W_HOUR_STEM;
        }
        if (pillars.hourBranch() != null) {
            yang += yangOfBranch(pillars.hourBranch()) * W_HOUR_BRANCH;
            yin  += yinOfBranch(pillars.hourBranch())  * W_HOUR_BRANCH;
        }
        int total = yang + yin;
        int yangPct = total == 0 ? 50 : (int) Math.round(100.0 * yang / total);
        int yinPct = 100 - yangPct;

        String dayElement = STEM_ELEMENT.getOrDefault(pillars.dayStem(), "목");
        return new Distribution(percentiles, yangPct, yinPct, dayElement, strongest, weakest);
    }

    // ── 내부 ─────────────────────────────────────────────────

    private static void addElementScore(Map<String, Integer> score, String char_, int weight, boolean isStem) {
        if (char_ == null) return;
        String element = isStem ? STEM_ELEMENT.get(char_) : BRANCH_ELEMENT.get(char_);
        if (element == null) return;
        score.merge(element, weight, Integer::sum);
    }

    private static int yangOfStem(String stem) {
        if (stem == null) return 0;
        Integer v = STEM_YINYANG.get(stem);
        return v != null && v > 0 ? 1 : 0;
    }
    private static int yinOfStem(String stem) {
        if (stem == null) return 0;
        Integer v = STEM_YINYANG.get(stem);
        return v != null && v < 0 ? 1 : 0;
    }
    private static int yangOfBranch(String br) {
        if (br == null) return 0;
        Integer v = BRANCH_YINYANG.get(br);
        return v != null && v > 0 ? 1 : 0;
    }
    private static int yinOfBranch(String br) {
        if (br == null) return 0;
        Integer v = BRANCH_YINYANG.get(br);
        return v != null && v < 0 ? 1 : 0;
    }
}
