package com.appdoggaebi.megaliferootback.fc.domain.response;

/**
 * FC 월간 목표 응답.
 *
 * <p>{@code targetMonth} 는 응답에서는 사용자 친화적인 yyyy-MM 으로 노출.
 * DB 에는 yyyyMM 으로 저장됨 (정렬 편의).
 */
public record FcMonthlyGoalDetail(
        Long id,
        String employeeCode,
        String targetMonth,       // yyyy-MM (예: "2026-05")
        Long goalAmount,
        Integer goalContracts,
        String registeredAt,      // yyyy-MM-dd HH:mm
        String modifiedAt
) {}
