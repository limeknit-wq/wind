package com.appdoggaebi.megaliferootback.fc.service;

import org.springframework.stereotype.Component;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

/**
 * 양력 → 음력 변환기.
 *
 * <p>1900~2050 양력 일자를 한국 음력으로 변환. 자동 생성된 데이터 테이블 임베드
 * ({@code /tmp/gen_lunar_v3.py} via Python {@code korean_lunar_calendar}).
 *
 * <h3>데이터 형식</h3>
 * <ul>
 *   <li>{@code LUNAR_EPOCH_OFFSETS[N]} — 음력 (1900+N)년 1월 1일의 1900-01-01 기준 일수 offset.</li>
 *   <li>{@code LUNAR_MONTH_DAYS[N]} — 13비트 패턴. bit 0..11 = 1~12월(1=30일/0=29일), bit 12 = 윤월 일수.</li>
 *   <li>{@code LUNAR_LEAP_MONTHS[N]} — 윤월 위치 (0=없음, 1~12=그 음력월 다음에 윤월 1개).</li>
 * </ul>
 *
 * <h3>예시</h3>
 * <pre>
 * solarToLunar(1991, 5, 7) → LunarDate(1991, 3, 23, false)
 * </pre>
 */
@Component
public class KoreanLunarConverter {

    public record LunarDate(int year, int month, int day, boolean isLeap) {}

    private static final LocalDate BASE = LocalDate.of(1900, 1, 1);
    public static final int LUNAR_START_YEAR = 1900;
    public static final int LUNAR_END_YEAR = 2050;

    /** 양력 → 음력 변환. */
    public LunarDate solarToLunar(LocalDate solar) {
        if (solar == null) throw new IllegalArgumentException("solar 필수");
        long dayDiff = ChronoUnit.DAYS.between(BASE, solar);
        if (dayDiff < 0 || solar.getYear() < LUNAR_START_YEAR || solar.getYear() > LUNAR_END_YEAR + 1) {
            throw new IllegalArgumentException("지원 범위 밖 (1900~2050): " + solar);
        }
        // 음력 년 찾기 — epoch_offsets[i] <= dayDiff 인 가장 큰 i
        int yi = LUNAR_END_YEAR - LUNAR_START_YEAR;
        for (int i = yi; i >= 0; i--) {
            if (LUNAR_EPOCH_OFFSETS[i] <= dayDiff) { yi = i; break; }
        }
        long n = dayDiff - LUNAR_EPOCH_OFFSETS[yi];
        int lunarYear = LUNAR_START_YEAR + yi;
        int monthDaysBits = LUNAR_MONTH_DAYS[yi];
        int leapMonth = LUNAR_LEAP_MONTHS[yi];

        for (int m = 1; m <= 12; m++) {
            int dim = ((monthDaysBits >> (m - 1)) & 1) == 1 ? 30 : 29;
            if (n < dim) {
                return new LunarDate(lunarYear, m, (int) n + 1, false);
            }
            n -= dim;
            if (leapMonth == m) {
                int leapDim = ((monthDaysBits >> 12) & 1) == 1 ? 30 : 29;
                if (n < leapDim) {
                    return new LunarDate(lunarYear, m, (int) n + 1, true);
                }
                n -= leapDim;
            }
        }
        // 데이터 일관성 깨진 경우 — 12월 30일로 폴백
        return new LunarDate(lunarYear, 12, 30, false);
    }

    // ── 데이터 테이블 (자동 생성, 1900-2050) ────────────────────────

    private static final int[] LUNAR_EPOCH_OFFSETS = {
        30, 414, 768, 1123, 1506, 1860, 2215, 2599, 2953, 3308,
        3692, 4046, 4430, 4784, 5138, 5522, 5877, 6231, 6615, 6970,
        7354, 7708, 8062, 8446, 8800, 9154, 9539, 9893, 10248, 10632,
        10986, 11369, 11723, 12078, 12462, 12817, 13171, 13555, 13909, 14293,
        14647, 15001, 15385, 15740, 16095, 16479, 16833, 17187, 17571, 17925,
        18309, 18663, 19018, 19402, 19757, 20111, 20495, 20849, 21233, 21587,
        21941, 22325, 22680, 23034, 23418, 23773, 24127, 24510, 24865, 25249,
        25603, 25958, 26342, 26696, 27050, 27434, 27788, 28172, 28526, 28881,
        29265, 29620, 29974, 30358, 30712, 31096, 31450, 31804, 32189, 32543,
        32898, 33282, 33636, 33990, 34373, 34728, 35112, 35467, 35821, 36205,
        36559, 36913, 37297, 37651, 38006, 38390, 38744, 39129, 39483, 39837,
        40221, 40575, 40929, 41313, 41668, 42052, 42406, 42761, 43145, 43499,
        43853, 44237, 44591, 44946, 45330, 45684, 46068, 46423, 46777, 47160,
        47515, 47869, 48253, 48608, 48992, 49346, 49700, 50084, 50438, 50792,
        51176, 51531, 51886, 52270, 52624, 53008, 53362, 53716, 54100, 54454,
        54809,
    };

    private static final int[] LUNAR_MONTH_DAYS = {
        0x0BD2, 0x0752, 0x0EA5, 0x0B2A, 0x064B, 0x0A9B, 0x1AA6, 0x056A, 0x0B59, 0x0BAA,
        0x0752, 0x0DA5, 0x0B25, 0x0A4B, 0x095B, 0x0AAD, 0x056A, 0x05B5, 0x0BA9, 0x0DD2,
        0x0D92, 0x0D25, 0x0D2D, 0x0956, 0x02B5, 0x0ADD, 0x06D4, 0x0DA9, 0x0ECA, 0x0E92,
        0x06A6, 0x0527, 0x0A57, 0x1956, 0x0ADA, 0x06D4, 0x1751, 0x0749, 0x1B13, 0x0A93,
        0x052B, 0x151B, 0x096D, 0x0B6A, 0x1DA4, 0x0BA4, 0x0B49, 0x0D4B, 0x0A95, 0x0AAB,
        0x052D, 0x0AAD, 0x1AAA, 0x0DB2, 0x0DA4, 0x1EA1, 0x0D4A, 0x0D95, 0x0A96, 0x0556,
        0x0575, 0x0AD5, 0x06D2, 0x0755, 0x0EA5, 0x0E4A, 0x064E, 0x0A9B, 0x0AD6, 0x056A,
        0x0B59, 0x0BB2, 0x0752, 0x0725, 0x0B2B, 0x0A4B, 0x09AB, 0x02AD, 0x056B, 0x15A9,
        0x0DA9, 0x0D92, 0x0D95, 0x0D25, 0x0E4D, 0x0A56, 0x02B6, 0x0AED, 0x06D4, 0x0DA9,
        0x0ED2, 0x0E92, 0x0D26, 0x052E, 0x0A57, 0x09B6, 0x0B5A, 0x06D4, 0x0769, 0x0749,
        0x0693, 0x0A97, 0x052B, 0x0A5B, 0x0AAE, 0x036A, 0x0DD5, 0x0BA4, 0x0B49, 0x0D53,
        0x0A95, 0x052D, 0x152D, 0x0AAD, 0x0BAA, 0x05D2, 0x0DA5, 0x0EAA, 0x0D4A, 0x0A95,
        0x0A9D, 0x0556, 0x0AB5, 0x0AD6, 0x06D2, 0x0765, 0x0EA5, 0x0E4A, 0x0656, 0x0C9B,
        0x055A, 0x056D, 0x0B69, 0x0F52, 0x0752, 0x0B25, 0x1B0B, 0x0A4B, 0x04AB, 0x02BB,
        0x056D, 0x0B69, 0x0DAA, 0x0D92, 0x0EA5, 0x0D25, 0x0A4D, 0x1A4D, 0x02B6, 0x05B5,
        0x12D1,
    };

    private static final int[] LUNAR_LEAP_MONTHS = {
        8, 0, 0, 5, 0, 0, 4, 0, 0, 2, 0, 6, 0, 0, 5, 0, 0, 2, 0, 7,
        0, 0, 5, 0, 0, 4, 0, 0, 2, 0, 6, 0, 0, 5, 0, 0, 3, 0, 7, 0,
        0, 6, 0, 0, 4, 0, 0, 2, 0, 7, 0, 0, 5, 0, 0, 3, 0, 8, 0, 0,
        6, 0, 0, 4, 0, 0, 3, 0, 7, 0, 0, 5, 0, 0, 4, 0, 8, 0, 0, 6,
        0, 0, 4, 0, 10, 0, 0, 6, 0, 0, 5, 0, 0, 3, 0, 8, 0, 0, 5, 0,
        0, 4, 0, 0, 2, 0, 7, 0, 0, 5, 0, 0, 3, 0, 9, 0, 0, 5, 0, 0,
        4, 0, 0, 2, 0, 6, 0, 0, 5, 0, 0, 3, 0, 11, 0, 0, 6, 0, 0, 5,
        0, 0, 2, 0, 7, 0, 0, 5, 0, 0, 3,
    };
}
