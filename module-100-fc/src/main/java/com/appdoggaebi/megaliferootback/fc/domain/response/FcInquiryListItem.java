package com.appdoggaebi.megaliferootback.fc.domain.response;

/**
 * 1:1 문의 목록 1행 응답.
 *
 * - author: 작성자 사원코드 (관리자는 평문 그대로 봄. 일반 FC는 본인 글만 보므로 본인 코드)
 * - status: "답변대기" / "답변완료"
 * - isMine: 본인 글 여부 (수정/삭제 버튼 노출 분기)
 * - replyCount: 0 또는 1 (1:1 관계)
 */
public record FcInquiryListItem(
        Long id,
        String category,
        String title,
        String author,
        String date,
        String status,
        boolean isMine,
        int replyCount
) {}
