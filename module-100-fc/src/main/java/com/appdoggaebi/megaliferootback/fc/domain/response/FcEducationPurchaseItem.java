package com.appdoggaebi.megaliferootback.fc.domain.response;

import java.math.BigDecimal;

/** 내 강의실 1행 (FC_교육구매 + 공용 카탈로그 메타 머지). */
public record FcEducationPurchaseItem(
        Long id,
        Long educationProductId,
        String title,
        String instructor,           // 공용에서 fetch
        String thumbnailUrl,         // 공용에서 fetch
        Integer totalLessons,        // 공용
        Integer totalMinutes,        // 공용
        BigDecimal progressPercent,
        String purchasedAt,          // yyyy-MM-dd HH:mm
        String accessEndsAt,         // null = 무제한
        String lastStudiedAt
) {}
