package com.appdoggaebi.megaliferootback.fc.service;

import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.time.temporal.ChronoUnit;

/**
 * 영업궁합 후보 정렬용 룰베이스 점수 계산기. 사용자에게 노출되지 않음 (selector 정렬 키).
 *
 * <pre>
 * 시작 50
 * + 진행상태: 진행 +30 / 대기 +10 / 계약 +5 / 취소 -10
 * + 최근 접촉: 24h +25 / 7일 +15 / 30일 +5 / 그 외 0
 * + 접촉 빈도: 30일 접촉 횟수 × 3 (max +15)
 * + 즐겨찾기: +10
 * → clamp [40, 99]
 * </pre>
 */
@Component
public class FcMatchScoreCalculator {

    public int compute(String progressStatus, LocalDateTime lastContactAt,
                       int recent30dContactCount, boolean favorite) {
        int score = 50;
        score += progressStatusPoints(progressStatus);
        score += recencyPoints(lastContactAt);
        score += Math.min(15, recent30dContactCount * 3);
        if (favorite) score += 10;
        return Math.max(40, Math.min(99, score));
    }

    private int progressStatusPoints(String s) {
        if (s == null) return 0;
        return switch (s) {
            case "진행" -> 30;
            case "대기" -> 10;
            case "계약" -> 5;
            case "취소" -> -10;
            default -> 0;
        };
    }

    private int recencyPoints(LocalDateTime lastContactAt) {
        if (lastContactAt == null) return 0;
        long hours = ChronoUnit.HOURS.between(lastContactAt, LocalDateTime.now());
        if (hours < 0) return 0;                  // future timestamp (방어)
        if (hours <= 24) return 25;
        if (hours <= 24L * 7) return 15;
        if (hours <= 24L * 30) return 5;
        return 0;
    }
}
