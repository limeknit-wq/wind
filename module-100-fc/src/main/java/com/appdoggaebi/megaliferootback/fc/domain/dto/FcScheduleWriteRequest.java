package com.appdoggaebi.megaliferootback.fc.domain.dto;

import java.time.LocalDate;
import java.time.LocalTime;

/**
 * 일정 신규/수정 요청.
 *
 * - scheduleType: '개인 일정' / '고객 미팅' / '교육' / '내부 일정'
 * - customerId: '고객 미팅'일 때만 필수, 다른 유형은 무시 (서버에서 null로 강제)
 * - allDay=true 면 startTime/endTime null이어도 무관 (서버에서 null로 강제)
 */
public record FcScheduleWriteRequest(
        String title,
        String scheduleType,
        Long customerId,
        LocalDate scheduleDate,
        LocalTime startTime,
        LocalTime endTime,
        Boolean allDay,
        String memo
) {}
