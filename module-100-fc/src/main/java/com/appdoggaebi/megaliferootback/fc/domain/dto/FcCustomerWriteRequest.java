package com.appdoggaebi.megaliferootback.fc.domain.dto;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

/**
 * 고객 등록/수정 공통 요청 DTO.
 *
 * 필수: name, phone, birthDate, dbTypeCode
 * 선택: gender(null=모름), 그 외 모두 null 허용
 *
 * tags 는 최대 3개. 4개 이상 전달되면 Service에서 앞 3개만 저장.
 *
 * latitude/longitude:
 * - 프론트 모달의 주소 검색에서 받은 값을 그대로 전달. 있으면 백엔드 geocode 생략.
 * - 엑셀 업로드 경로에서는 null → 서비스가 addressMain으로 자체 geocode.
 *
 * 등록 시 출처구분 = '수동' 고정. DB스토어 자동 등록은 별도 메서드.
 */
public record FcCustomerWriteRequest(
        String name,
        String phone,
        LocalDate birthDate,
        String gender,
        String occupation,
        String email,
        String region,
        String addressMain,
        String addressDetail,
        String dbTypeCode,
        String progressStatus,
        LocalDateTime consultAt,
        List<String> tags,
        String memo,
        BigDecimal latitude,
        BigDecimal longitude,
        // ── 사주풀이 등 분석용 (선택 입력, 모두 null 가능) ──
        String calendarType,   // '양력' / '음력' / null
        Integer birthHour,     // 0~23
        Integer birthMinute    // 0~59
) {}
