package com.appdoggaebi.megaliferootback.fc.domain.response;

/**
 * 일정 1건 응답 (캘린더 셀, 사이드바, 상세 모두 공용).
 *
 * - scheduleDate: yyyy-MM-dd
 * - startTime/endTime: HH:mm (종일이면 null)
 * - customerName: customerId가 있을 때만 채움 (UI에 같이 표시)
 */
public record FcScheduleItem(
        Long id,
        String title,
        String scheduleType,        // '개인 일정' / '고객 미팅' / '교육' / '내부 일정'
        Long customerId,
        String customerName,
        String scheduleDate,
        String startTime,
        String endTime,
        boolean allDay,
        String memo,
        String registeredAt,        // yyyy-MM-dd HH:mm
        String modifiedAt
) {}
