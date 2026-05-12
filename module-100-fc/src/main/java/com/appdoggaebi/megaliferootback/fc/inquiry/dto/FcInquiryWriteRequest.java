package com.appdoggaebi.megaliferootback.fc.inquiry.dto;

import java.util.List;

/**
 * 1:1 문의 작성/수정 요청 (multipart의 'metadata' part).
 *
 * - category: '서비스' / '계정 관리' / 'DB' / '주문/결제' / '기타'
 * - existingImageIds: 수정 시 유지할 기존 이미지 ID 목록. create 시 무시
 *
 * 새 이미지는 multipart의 'images' part로 별도 전송.
 */
public record FcInquiryWriteRequest(
        String category,
        String title,
        String content,
        List<Long> existingImageIds
) {}
