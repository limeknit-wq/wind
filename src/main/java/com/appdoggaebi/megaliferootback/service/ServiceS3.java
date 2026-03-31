package com.appdoggaebi.megaliferootback.service;

import com.appdoggaebi.megaliferootback.domain.request.RequestS3;
import com.appdoggaebi.megaliferootback.domain.response.ResponseS3;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import software.amazon.awssdk.services.s3.model.GetObjectRequest;
import software.amazon.awssdk.services.s3.model.PutObjectRequest;
import software.amazon.awssdk.services.s3.presigner.S3Presigner;
import software.amazon.awssdk.services.s3.presigner.model.GetObjectPresignRequest;
import software.amazon.awssdk.services.s3.presigner.model.PutObjectPresignRequest;

import java.time.Duration;
import java.util.UUID;

@Service
@Slf4j
@RequiredArgsConstructor
public class ServiceS3 {
    private final S3Presigner s3Presigner;

    @Value("${cloud.aws.s3.bucket}")
    private String bucket;

    @Value("${cloud.aws.region}")
    private String region;

    /**
     * S3 URL에서 key를 추출하여 presigned GET URL을 생성한다.
     */
    public String generatePresignedGetUrl(String fileUrl) {
        try {
            // https://{bucket}.s3.{region}.amazonaws.com/{key} 형식에서 key 추출
            String prefix = "https://" + bucket + ".s3." + region + ".amazonaws.com/";
            String key = fileUrl.substring(prefix.length());

            GetObjectRequest getObjectRequest = GetObjectRequest.builder()
                    .bucket(bucket)
                    .key(key)
                    .build();

            GetObjectPresignRequest presignRequest = GetObjectPresignRequest.builder()
                    .signatureDuration(Duration.ofHours(1))
                    .getObjectRequest(getObjectRequest)
                    .build();

            return s3Presigner.presignGetObject(presignRequest).url().toString();
        } catch (Exception e) {
            log.error("Presigned GET URL 생성 실패: {}", e.getMessage());
            return fileUrl;
        }
    }

    public ResponseS3 generatePresignedUrl(RequestS3 request) {
        ResponseS3 response = new ResponseS3();
        try {
            String key = "videos/" + UUID.randomUUID() + "_" + request.getFileName();

            PutObjectRequest objectRequest = PutObjectRequest.builder()
                    .bucket(bucket)
                    .key(key)
                    .contentType(request.getContentType())
                    .build();

            PutObjectPresignRequest presignRequest = PutObjectPresignRequest.builder()
                    .signatureDuration(Duration.ofMinutes(10))
                    .putObjectRequest(objectRequest)
                    .build();

            String presignedUrl = s3Presigner.presignPutObject(presignRequest).url().toString();
            String fileUrl = "https://" + bucket + ".s3." + region + ".amazonaws.com/" + key;

            response.setResult(true);
            response.setMessage("Presigned URL 생성 성공");
            response.setPresignedUrl(presignedUrl);
            response.setFileUrl(fileUrl);
        } catch (Exception e) {
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }
}
