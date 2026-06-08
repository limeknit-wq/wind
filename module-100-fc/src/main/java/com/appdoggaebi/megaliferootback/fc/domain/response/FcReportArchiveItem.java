package com.appdoggaebi.megaliferootback.fc.domain.response;

/**
 * 발급된 보고서 1건. PlannerCustomerDetail 의 보고서 카드에 표시.
 */
public record FcReportArchiveItem(
        Long id,
        String reportType,
        String issuedAt,        // yyyy-MM-dd HH:mm
        Long fileSize,
        Integer pageCount,
        /** 자동완성 선택으로 연결된 보고서이면 true, 이름+휴대전화 매칭이면 false */
        boolean linkedById
) {}
