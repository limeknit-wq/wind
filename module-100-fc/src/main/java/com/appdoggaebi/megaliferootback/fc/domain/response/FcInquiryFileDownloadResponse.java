package com.appdoggaebi.megaliferootback.fc.domain.response;

/** 1:1 문의 첨부파일 다운로드 응답 — S3 사전서명 URL. */
public record FcInquiryFileDownloadResponse(
        Long fileId,
        String fileName,
        Long fileSize,
        String url
) {}
