package com.appdoggaebi.megaliferootback.fc.domain.dto;

/**
 * FC 월간 목표 등록/수정 요청.
 * <ul>
 *   <li>goalAmount: 원 단위 정수 (0 이상). 1000원이 1000으로 들어옴 — 프론트에서 콤마 제거 후 전송.</li>
 *   <li>goalContracts: 계약 건수 (0 이상).</li>
 * </ul>
 */
public record FcMonthlyGoalWriteRequest(
        Long goalAmount,
        Integer goalContracts
) {}
