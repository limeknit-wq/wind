package com.appdoggaebi.megaliferootback.fc.domain.response;

/**
 * 접촉이력 타임라인 1행.
 *
 * - contactedAt: 'yyyy-MM-dd HH:mm' 포맷
 * - attachment: 첨부 있으면 표시용 메타. 없으면 null
 */
public record FcCustomerContactItem(
        Long id,
        String contactType,
        String content,
        String contactedAt,
        Attachment attachment
) {
    public record Attachment(String fileName, Long fileSize) {}
}
