package com.appdoggaebi.megaliferootback.fc.notice.service;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import software.amazon.awssdk.core.sync.RequestBody;
import software.amazon.awssdk.services.s3.S3Client;
import software.amazon.awssdk.services.s3.model.DeleteObjectRequest;
import software.amazon.awssdk.services.s3.model.GetObjectRequest;
import software.amazon.awssdk.services.s3.model.PutObjectRequest;
import software.amazon.awssdk.services.s3.presigner.S3Presigner;
import software.amazon.awssdk.services.s3.presigner.model.GetObjectPresignRequest;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.UUID;

/**
 * FC 공지 첨부파일 S3 처리 헬퍼.
 *
 * - 키 구조: fc/notice/{noticeId}/{uuid}
 * - 원본 파일명은 DB(파일명)에 저장. S3 key는 UUID라 인코딩 이슈 없음
 * - 다운로드: 사전서명 GET URL (기본 TTL 10분)
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class FcNoticeS3Service {

    private static final String KEY_PREFIX = "fc/notice/";
    private static final Duration DEFAULT_PRESIGN_TTL = Duration.ofMinutes(10);

    @Qualifier("fcS3Client")
    private final S3Client s3Client;

    @Qualifier("fcS3Presigner")
    private final S3Presigner s3Presigner;

    @Value("${cloud.aws.s3.bucket}")
    private String bucket;

    /** 파일 1개를 S3에 업로드하고 메타 반환. */
    public UploadResult upload(MultipartFile file, Long noticeId) {
        String storedName = UUID.randomUUID().toString();
        String key = KEY_PREFIX + noticeId + "/" + storedName;
        try {
            PutObjectRequest req = PutObjectRequest.builder()
                    .bucket(bucket)
                    .key(key)
                    .contentType(file.getContentType() != null ? file.getContentType() : "application/octet-stream")
                    .contentLength(file.getSize())
                    .build();
            s3Client.putObject(req, RequestBody.fromInputStream(file.getInputStream(), file.getSize()));
            return new UploadResult(file.getOriginalFilename(), storedName, key, file.getSize());
        } catch (IOException e) {
            throw new RuntimeException("S3 업로드 실패: " + file.getOriginalFilename(), e);
        }
    }

    /** S3 객체 삭제 (key가 null/blank이면 noop). 실패해도 예외 전파 안 함(로그만). */
    public void delete(String key) {
        if (key == null || key.isBlank()) return;
        try {
            s3Client.deleteObject(DeleteObjectRequest.builder().bucket(bucket).key(key).build());
        } catch (Exception e) {
            log.warn("S3 삭제 실패 key={}: {}", key, e.getMessage());
        }
    }

    /**
     * 다운로드용 사전서명 URL 발급.
     * ResponseContentDisposition: attachment 로 override해서 브라우저가 인라인 표시(PDF/이미지)
     * 대신 강제 다운로드하도록 함. 한글 파일명은 RFC 5987 filename* 사용.
     */
    public String presignedGetUrl(String key, String downloadFileName) {
        return presignedGetUrl(key, downloadFileName, DEFAULT_PRESIGN_TTL);
    }

    public String presignedGetUrl(String key, String downloadFileName, Duration ttl) {
        String safeName = downloadFileName == null || downloadFileName.isBlank() ? "download" : downloadFileName;
        String encoded = URLEncoder.encode(safeName, StandardCharsets.UTF_8).replace("+", "%20");
        String disposition = "attachment; filename*=UTF-8''" + encoded;

        GetObjectRequest objReq = GetObjectRequest.builder()
                .bucket(bucket)
                .key(key)
                .responseContentDisposition(disposition)
                .build();
        GetObjectPresignRequest presign = GetObjectPresignRequest.builder()
                .signatureDuration(ttl)
                .getObjectRequest(objReq)
                .build();
        return s3Presigner.presignGetObject(presign).url().toString();
    }

    /** 다운로드용 InputStream(전체 다운로드 zip 생성 시 사용). */
    public software.amazon.awssdk.core.ResponseInputStream<software.amazon.awssdk.services.s3.model.GetObjectResponse>
            openStream(String key) {
        return s3Client.getObject(GetObjectRequest.builder().bucket(bucket).key(key).build());
    }

    public record UploadResult(String originalName, String storedName, String key, long size) {}
}
