package com.appdoggaebi.megaliferootback.fc.domain.dto;

import java.time.LocalDateTime;

/**
 * 접촉이력 등록 요청 DTO (multipart의 'metadata' part).
 *
 * - contactType: '전화'/'문자'/'방문'/'일정'/'기타' 또는 null
 * - content: 내용 (필수)
 * - contactedAt: 접촉일시. null 이면 서버에서 LocalDateTime.now() 적용
 *
 * 단일 파일 첨부는 multipart의 'file' part로 별도 전송 (선택).
 */
public record FcCustomerContactWriteRequest(
        String contactType,
        String content,
        LocalDateTime contactedAt
) {}
