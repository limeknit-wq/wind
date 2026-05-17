package com.appdoggaebi.megaliferootback.fc.domain.response;

/**
 * 개별 첨부파일 다운로드 응답 — S3 사전서명 URL.
 * 프론트는 받은 url을 그대로 GET하면 다운로드됨 (TTL 10분).
 */
public record FcNoticeFileDownloadResponse(
        Long fileId,
        String fileName,
        Long fileSize,
        String url
) {}
