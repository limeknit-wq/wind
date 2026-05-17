package com.appdoggaebi.megaliferootback.fc.domain.response;

import java.util.List;

/**
 * 공지사항 상세 응답 DTO.
 *
 * 프론트 PlannerNoticeDetail.tsx의 NoticeDetail 구조에 매핑.
 * 이전글/다음글 정보(prev/next)를 서버에서 계산해서 함께 보냄 (별도 호출 불필요).
 */
public record FcNoticeDetail(
        Long id,
        String badge,
        String badgeLabel,
        String category,
        String title,
        String content,
        String author,
        String department,
        String date,
        Integer views,
        List<FileItem> files,
        NoticeNav prev,
        NoticeNav next
) {
    public record FileItem(Long id, String name, Long size) {}

    public record NoticeNav(Long id, String title) {}
}
