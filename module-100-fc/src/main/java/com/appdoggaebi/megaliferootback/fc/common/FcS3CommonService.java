package com.appdoggaebi.megaliferootback.fc.common;

import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.web.multipart.MultipartFile;
import software.amazon.awssdk.core.ResponseInputStream;
import software.amazon.awssdk.core.sync.RequestBody;
import software.amazon.awssdk.services.s3.S3Client;
import software.amazon.awssdk.services.s3.model.DeleteObjectRequest;
import software.amazon.awssdk.services.s3.model.GetObjectRequest;
import software.amazon.awssdk.services.s3.model.GetObjectResponse;
import software.amazon.awssdk.services.s3.model.PutObjectRequest;
import software.amazon.awssdk.services.s3.presigner.S3Presigner;
import software.amazon.awssdk.services.s3.presigner.model.GetObjectPresignRequest;

import java.io.IOException;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.UUID;

/**
 * FC 모듈 공통 S3 헬퍼.
 *
 * keyPrefix는 호출자가 결정 — 예: "fc/notice/{id}/", "fc/inquiry/{id}/"
 * 다운로드 URL은 attachment Content-Disposition 강제 (cross-origin 다이얼로그 회피용 fetch+blob 처리는 프론트에서).
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class FcS3CommonService {

    private static final Duration DEFAULT_PRESIGN_TTL = Duration.ofMinutes(10);

    @Qualifier("fcS3Client")
    private final S3Client s3Client;

    @Qualifier("fcS3Presigner")
    private final S3Presigner s3Presigner;

    @Value("${cloud.aws.s3.bucket}")
    private String bucket;

    public UploadResult upload(MultipartFile file, String keyPrefix) {
        String storedName = UUID.randomUUID().toString();
        String key = (keyPrefix.endsWith("/") ? keyPrefix : keyPrefix + "/") + storedName;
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

    public void delete(String key) {
        if (key == null || key.isBlank()) return;
        try {
            s3Client.deleteObject(DeleteObjectRequest.builder().bucket(bucket).key(key).build());
        } catch (Exception e) {
            log.warn("S3 삭제 실패 key={}: {}", key, e.getMessage());
        }
    }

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

    /** 이미지 inline 표시용 (Content-Disposition 미적용). 상세에서 img src로 사용. */
    public String presignedInlineUrl(String key) {
        return presignedInlineUrl(key, DEFAULT_PRESIGN_TTL);
    }

    public String presignedInlineUrl(String key, Duration ttl) {
        GetObjectRequest objReq = GetObjectRequest.builder().bucket(bucket).key(key).build();
        GetObjectPresignRequest presign = GetObjectPresignRequest.builder()
                .signatureDuration(ttl)
                .getObjectRequest(objReq)
                .build();
        return s3Presigner.presignGetObject(presign).url().toString();
    }

    public ResponseInputStream<GetObjectResponse> openStream(String key) {
        return s3Client.getObject(GetObjectRequest.builder().bucket(bucket).key(key).build());
    }

    public record UploadResult(String originalName, String storedName, String key, long size) {}
}
