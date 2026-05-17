package com.appdoggaebi.megaliferootback.fc.domain.response;

/**
 * 공지사항 목록 1행 응답 DTO.
 *
 * 프론트 인터페이스(PlannerNotice.tsx의 NoticeItem)에 1:1 매핑.
 *
 * - badge: "urgent" / "system" / null (DB의 중요도 한글값을 프론트 enum으로 변환)
 * - date: "YYYY-MM-DD" 문자열 (DB의 등록일시를 포맷팅)
 * - isNew: 등록일시가 최근 N일 이내인지 (Service에서 계산)
 */
public record FcNoticeListItem(
        Long id,
        String badge,
        String category,
        String title,
        String author,
        String date,
        Integer views,
        boolean hasFile,
        boolean isNew
) {}
