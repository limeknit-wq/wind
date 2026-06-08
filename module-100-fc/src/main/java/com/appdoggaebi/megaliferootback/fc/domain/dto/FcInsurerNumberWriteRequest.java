package com.appdoggaebi.megaliferootback.fc.domain.dto;

/**
 * 보험사 번호 등록/수정 요청.
 * fax / managerPhone 은 형식 무관(010-1234-5678 / 01012345678 둘 다 OK) — 서버에서 숫자만 추출하여 저장.
 */
public record FcInsurerNumberWriteRequest(
        String insurer,
        String fax,
        String managerPhone,
        String memo
) {}
