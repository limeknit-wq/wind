package com.appdoggaebi.megaliferootback.fc.service;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

import java.time.LocalDate;

/**
 * 토정비결 본괘 산출기.
 *
 * <h3>알고리즘 (정통 토정비결 공식)</h3>
 * <ul>
 *   <li>상괘 = ((음력 생년 + 음력 생월) % 8) + 1   → 1~8</li>
 *   <li>중괘 = 음력 생일 % 6, 0이면 6                → 1~6</li>
 *   <li>하괘 = (출생 시지 index 0~11) % 3 + 1     → 1~3</li>
 *   <li>본괘 번호 = 상괘 × 100 + 중괘 × 10 + 하괘 → 111 ~ 863</li>
 * </ul>
 *
 * <h3>시간 미입력 처리</h3>
 * <p>시간 미입력 → 자시(子時, index 0) 가정.
 *
 * <h3>음력 변환</h3>
 * <p>{@link KoreanLunarConverter} 사용. 양력 입력만 지원 — 음력 입력은 양력으로 그대로 처리.
 *
 * <h3>검증</h3>
 * <p>김종완 1991-05-07 양력, 시간 미상 → 음력 1991-3-23, 자시 → 상괘 3, 중괘 5, 하괘 1 → <b>351괘</b>
 *   (PDF "水雷屯 · 351괘" 와 일치).
 */
@Component
@RequiredArgsConstructor
public class TojeongCalculator {

    private final KoreanLunarConverter lunarConverter;

    /** 본괘 산출 결과 — 번호 + 상괘/중괘/하괘 분해 + 사용된 음력 생년월일. */
    public record GwaNumber(
            int number,         // 111~863 (실제로는 상괘1-8, 중괘1-6, 하괘1-3 조합)
            int upper,          // 1~8
            int middle,         // 1~6
            int lower,          // 1~3
            int lunarYear,
            int lunarMonth,
            int lunarDay,
            boolean isLeapMonth
    ) {}

    /**
     * @param birthDate    생년월일 (양력. 음력 입력은 일단 양력 그대로 처리)
     * @param calendarType "양력"/"음력"/null
     * @param birthHour    0~23, null 가능 (자시 가정)
     */
    public GwaNumber calculate(LocalDate birthDate, String calendarType, Integer birthHour) {
        if (birthDate == null) throw new IllegalArgumentException("birthDate 필수");

        // 양력 → 음력 변환
        KoreanLunarConverter.LunarDate lunar = lunarConverter.solarToLunar(birthDate);

        // 상괘
        int upper = ((lunar.year() + lunar.month()) % 8) + 1;
        // 중괘 — 음력일 % 6 → 0 이면 6
        int middleMod = lunar.day() % 6;
        int middle = middleMod == 0 ? 6 : middleMod;
        // 하괘 — 시지 index(0~11) % 3 + 1
        int hourBranch = birthHour == null ? 0 : hourBranchIndex(birthHour);
        int lower = (hourBranch % 3) + 1;

        int number = upper * 100 + middle * 10 + lower;

        return new GwaNumber(number, upper, middle, lower,
                lunar.year(), lunar.month(), lunar.day(), lunar.isLeap());
    }

    /**
     * 출생 시 → 시지(子=0, 丑=1, ..., 亥=11).
     * 子時 = 23:00~01:00, 丑時 = 01:00~03:00, ...
     */
    private static int hourBranchIndex(int hour) {
        if (hour < 0 || hour > 23) hour = 0;
        return ((hour + 1) / 2) % 12;
    }
}
