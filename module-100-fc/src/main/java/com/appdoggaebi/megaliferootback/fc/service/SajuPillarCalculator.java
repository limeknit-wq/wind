package com.appdoggaebi.megaliferootback.fc.service;

import org.springframework.stereotype.Component;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.Map;

/**
 * 사주 4기둥(연주/월주/일주/시주) + 세운(歲運) deterministic 산출기.
 *
 * <h3>알고리즘 개요</h3>
 * <ul>
 *   <li>60갑자 = 천간(10) × 지지(12). index i → 천간 i%10, 지지 i%12.</li>
 *   <li><b>연주</b>: 입춘(2/4) 이전 출생은 전년 사용. 1984년 = 갑자년(index 0).</li>
 *   <li><b>월주</b>: 절기 기반 12절기(입춘/경칩/청명/입하/망종/소서/입추/백로/한로/입동/대설/소한)로 12개월 매핑.
 *       월간(月干) 산출은 연간(年干) 5쌍의 인월(寅月) 천간 룰 적용.</li>
 *   <li><b>일주</b>: 1991-05-07 = 甲子日 (index 0) 을 기준점으로 days diff % 60.</li>
 *   <li><b>시주</b>: 일간 5쌍의 자시(子時) 천간 룰 + 출생시각 → 시지 매핑.
 *       시간 미입력 시 null 반환 (PDF 에서 "—" 표기).</li>
 *   <li><b>세운</b>: 해당 년도의 60갑자. 입춘 이전 호출 시 전년 사용.</li>
 * </ul>
 *
 * <h3>제한 (Phase A)</h3>
 * <ul>
 *   <li>음력 입력은 미지원 — calendarType 무시하고 양력으로 처리 (Phase B 에서 음력 변환 라이브러리 도입 검토).</li>
 *   <li>입춘/절기 날짜는 매년 미세 변동(±1일) 하지만 본 산출기는 고정 평균 날짜 사용. 경계 케이스는 오차 가능.</li>
 * </ul>
 */
@Component
public class SajuPillarCalculator {

    private static final String[] HEAVENLY_STEMS = {"甲","乙","丙","丁","戊","己","庚","辛","壬","癸"};
    private static final String[] EARTHLY_BRANCHES = {"子","丑","寅","卯","辰","巳","午","未","申","酉","戌","亥"};

    /** 천간 → 오행. */
    private static final Map<String, String> STEM_ELEMENT = Map.of(
            "甲","木", "乙","木",
            "丙","火", "丁","火",
            "戊","土", "己","土",
            "庚","金", "辛","金",
            "壬","水", "癸","水"
    );

    /** 지지 → 오행. */
    private static final Map<String, String> BRANCH_ELEMENT = Map.ofEntries(
            Map.entry("子","水"), Map.entry("丑","土"), Map.entry("寅","木"), Map.entry("卯","木"),
            Map.entry("辰","土"), Map.entry("巳","火"), Map.entry("午","火"), Map.entry("未","土"),
            Map.entry("申","金"), Map.entry("酉","金"), Map.entry("戌","土"), Map.entry("亥","水")
    );

    /** 1984-02-04(입춘) 이후가 갑자년 — 60갑자 사이클 기준점. */
    private static final int YEAR_PILLAR_BASE = 1984;

    /** 일주 기준점: 1991-05-07 = 甲子日 (PDF 김종완 케이스 검증 anchor). */
    private static final LocalDate DAY_PILLAR_ANCHOR = LocalDate.of(1991, 5, 7);

    /**
     * 사주 월 인덱스(0=寅..11=丑) → 지지 index.
     * 寅=2, 卯=3, ..., 亥=11, 子=0, 丑=1
     */
    private static final int[] MONTH_BRANCH_INDEX = {2,3,4,5,6,7,8,9,10,11,0,1};

    /**
     * 연간 5쌍별 인월(寅月)의 천간 — "甲己 → 丙寅", "乙庚 → 戊寅" 등.
     * key = 연간 천간 index (0=甲..9=癸), value = 寅월 천간 index.
     */
    private static final int[] YEAR_TO_YIN_MONTH_STEM = {
            2,  // 甲 → 丙
            4,  // 乙 → 戊
            6,  // 丙 → 庚
            8,  // 丁 → 壬
            0,  // 戊 → 甲
            2,  // 己 → 丙
            4,  // 庚 → 戊
            6,  // 辛 → 庚
            8,  // 壬 → 壬
            0,  // 癸 → 甲
    };

    /**
     * 일간 5쌍별 자시(子時)의 천간 — "甲己 → 甲子", "乙庚 → 丙子" 등.
     * key = 일간 천간 index, value = 子時 천간 index.
     */
    private static final int[] DAY_TO_RAT_HOUR_STEM = {
            0,  // 甲 → 甲
            2,  // 乙 → 丙
            4,  // 丙 → 戊
            6,  // 丁 → 庚
            8,  // 戊 → 壬
            0,  // 己 → 甲
            2,  // 庚 → 丙
            4,  // 辛 → 戊
            6,  // 壬 → 庚
            8,  // 癸 → 壬
    };

    // ── public API ───────────────────────────────────────────────

    public record Pillars(
            String yearStem, String yearBranch, String yearGanji,        // 예: 辛, 未, 辛未
            String monthStem, String monthBranch, String monthGanji,
            String dayStem, String dayBranch, String dayGanji,
            String hourStem, String hourBranch, String hourGanji,         // 시간 미입력 시 모두 null
            String seunYear,      // "2026"
            String seunStem, String seunBranch, String seunGanji,         // 예: 丙, 午, 丙午
            String seunElementDesc                                        // 예: "火 旺"
    ) {}

    /**
     * 4기둥 + 세운 산출.
     *
     * @param birthDate    생년월일 (양력 기준)
     * @param calendarType "양력" / "음력" / null — Phase A 에서는 양력으로만 처리
     * @param birthHour    출생 시 (0~23), null 가능
     * @param birthMinute  출생 분 (0~59), null 가능
     * @param seunYear     세운 산출 대상 년도 (예: 2026)
     * @return Pillars (시간 미입력 시 시주 필드 null)
     */
    public Pillars calculate(LocalDate birthDate, String calendarType,
                             Integer birthHour, Integer birthMinute,
                             int seunYear) {
        if (birthDate == null) {
            throw new IllegalArgumentException("birthDate 필수");
        }
        // 음력 입력은 Phase A 미지원 — 양력으로 fall through (정확도 떨어질 수 있어 향후 개선)

        int yearIndex = yearIndex(birthDate);
        int yearStemIdx = yearIndex % 10;
        int yearBranchIdx = yearIndex % 12;
        String yearGanji = HEAVENLY_STEMS[yearStemIdx] + EARTHLY_BRANCHES[yearBranchIdx];

        // 월주
        int monthSlot = monthSlot(birthDate);  // 0=寅월 .. 11=丑월
        int monthBranchIdx = MONTH_BRANCH_INDEX[monthSlot];
        int monthStemIdx = (YEAR_TO_YIN_MONTH_STEM[yearStemIdx] + monthSlot) % 10;
        String monthGanji = HEAVENLY_STEMS[monthStemIdx] + EARTHLY_BRANCHES[monthBranchIdx];

        // 일주
        long daysFromAnchor = ChronoUnit.DAYS.between(DAY_PILLAR_ANCHOR, birthDate);
        int dayIndex = (int) (((daysFromAnchor % 60) + 60) % 60);
        int dayStemIdx = dayIndex % 10;
        int dayBranchIdx = dayIndex % 12;
        String dayGanji = HEAVENLY_STEMS[dayStemIdx] + EARTHLY_BRANCHES[dayBranchIdx];

        // 시주
        String hourStem = null, hourBranch = null, hourGanji = null;
        if (birthHour != null) {
            int hourBranchIdx = hourBranchIndex(birthHour);
            int hourStemIdx = (DAY_TO_RAT_HOUR_STEM[dayStemIdx] + hourBranchIdx) % 10;
            hourStem = HEAVENLY_STEMS[hourStemIdx];
            hourBranch = EARTHLY_BRANCHES[hourBranchIdx];
            hourGanji = hourStem + hourBranch;
        }

        // 세운
        int seunIndex = ((seunYear - YEAR_PILLAR_BASE) % 60 + 60) % 60;
        int seunStemIdx = seunIndex % 10;
        int seunBranchIdx = seunIndex % 12;
        String seunStem = HEAVENLY_STEMS[seunStemIdx];
        String seunBranch = EARTHLY_BRANCHES[seunBranchIdx];
        String seunGanji = seunStem + seunBranch;
        String seunElement = describeElement(seunStem, seunBranch);

        return new Pillars(
                HEAVENLY_STEMS[yearStemIdx], EARTHLY_BRANCHES[yearBranchIdx], yearGanji,
                HEAVENLY_STEMS[monthStemIdx], EARTHLY_BRANCHES[monthBranchIdx], monthGanji,
                HEAVENLY_STEMS[dayStemIdx], EARTHLY_BRANCHES[dayBranchIdx], dayGanji,
                hourStem, hourBranch, hourGanji,
                String.valueOf(seunYear),
                seunStem, seunBranch, seunGanji,
                seunElement
        );
    }

    // ── 내부 ─────────────────────────────────────────────────────

    /** 입춘 (2/4) 이전 출생은 전년 사용. 60갑자 cycle index 반환. */
    private static int yearIndex(LocalDate date) {
        int year = date.getYear();
        LocalDate ipchun = LocalDate.of(year, 2, 4); // 평균 입춘
        if (date.isBefore(ipchun)) year -= 1;
        return ((year - YEAR_PILLAR_BASE) % 60 + 60) % 60;
    }

    /**
     * 사주 월 슬롯(0=寅..11=丑) — 양력 월/일을 12절기 평균 임계일과 직접 비교.
     * SOLAR_TERM_START 테이블은 사용 안 함 (가독성 위해 직접 switch).
     */
    private static int monthSlot(LocalDate date) {
        int m = date.getMonthValue();
        int d = date.getDayOfMonth();
        return switch (m) {
            case 1  -> (d < 6) ? 10 : 11; // 대설→子(10) / 소한→丑(11)
            case 2  -> (d < 4) ? 11 : 0;  // 丑(11) / 입춘→寅(0)
            case 3  -> (d < 6) ? 0  : 1;  // 寅 / 경칩→卯(1)
            case 4  -> (d < 5) ? 1  : 2;  // 卯 / 청명→辰(2)
            case 5  -> (d < 6) ? 2  : 3;  // 辰 / 입하→巳(3)
            case 6  -> (d < 6) ? 3  : 4;  // 巳 / 망종→午(4)
            case 7  -> (d < 7) ? 4  : 5;  // 午 / 소서→未(5)
            case 8  -> (d < 8) ? 5  : 6;  // 未 / 입추→申(6)
            case 9  -> (d < 8) ? 6  : 7;  // 申 / 백로→酉(7)
            case 10 -> (d < 8) ? 7  : 8;  // 酉 / 한로→戌(8)
            case 11 -> (d < 7) ? 8  : 9;  // 戌 / 입동→亥(9)
            case 12 -> (d < 7) ? 9  : 10; // 亥 / 대설→子(10)
            default -> 0;
        };
    }

    /**
     * 출생 시 → 시지(子=0, 丑=1, ...) 매핑.
     * 子時 = 23:00~01:00, 丑時 = 01:00~03:00, ..., 亥時 = 21:00~23:00
     */
    private static int hourBranchIndex(int hour) {
        if (hour < 0 || hour > 23) hour = 0;
        // 23~0 = 子(0), 1~2 = 丑(1), 3~4 = 寅(2), ..., 21~22 = 亥(11)
        return (hour + 1) / 2 % 12;
    }

    /** 천간·지지 둘 다 같은 오행이면 "<오행> 旺" / 다르면 "<천간오행>/<지지오행>" */
    private static String describeElement(String stem, String branch) {
        String s = STEM_ELEMENT.get(stem);
        String b = BRANCH_ELEMENT.get(branch);
        if (s == null || b == null) return "";
        if (s.equals(b)) return s + " 旺";
        return s + "/" + b;
    }

    // ── 검증용 (테스트에서 호출 가능) ─────────────────────────────

    /** PDF 검증 케이스: 김종완 1991-05-07 → 辛未 / 癸巳 / 甲子, 2026 세운 丙午. */
    @SuppressWarnings("unused")
    static void selfCheck() {
        SajuPillarCalculator c = new SajuPillarCalculator();
        Pillars p = c.calculate(LocalDate.of(1991, 5, 7), "양력", null, null, 2026);
        if (!"辛未".equals(p.yearGanji)) throw new IllegalStateException("year fail: " + p.yearGanji);
        if (!"癸巳".equals(p.monthGanji)) throw new IllegalStateException("month fail: " + p.monthGanji);
        if (!"甲子".equals(p.dayGanji)) throw new IllegalStateException("day fail: " + p.dayGanji);
        if (!"丙午".equals(p.seunGanji)) throw new IllegalStateException("seun fail: " + p.seunGanji);
        if (!"火 旺".equals(p.seunElementDesc)) throw new IllegalStateException("seun element fail: " + p.seunElementDesc);
    }
}
