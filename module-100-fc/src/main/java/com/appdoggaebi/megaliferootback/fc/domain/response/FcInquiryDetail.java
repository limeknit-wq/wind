package com.appdoggaebi.megaliferootback.fc.domain.response;

import java.util.List;

/**
 * 1:1 문의 상세 응답.
 *
 * - reply: nullable. 답변 있으면 Reply 객체
 * - isMine: 본인 글 여부 (수정/삭제 권한 UI 분기)
 * - images: 첨부 이미지 목록 (id, name, presigned inline URL 포함)
 * - prev/next: 이전/다음글 (admin은 전체, 일반 FC는 본인 글 범위). 없으면 null
 */
public record FcInquiryDetail(
        Long id,
        String category,
        String title,
        String content,
        String author,
        String date,
        Integer views,
        boolean isMine,
        List<ImageItem> images,
        Reply reply,
        InquiryNav prev,
        InquiryNav next
) {
    /** 상세에서 inline 표시용 이미지. url은 presigned (TTL 10분). */
    public record ImageItem(Long id, String name, Long size, String url) {}

    public record Reply(Long id, String content, String replier, String date) {}

    public record InquiryNav(Long id, String title) {}
}
