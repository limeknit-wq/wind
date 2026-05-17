package com.appdoggaebi.megaliferootback.fc.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import software.amazon.awssdk.auth.credentials.AwsBasicCredentials;
import software.amazon.awssdk.auth.credentials.StaticCredentialsProvider;
import software.amazon.awssdk.regions.Region;
import software.amazon.awssdk.services.s3.S3Client;
import software.amazon.awssdk.services.s3.presigner.S3Presigner;

/**
 * FC 모듈 전용 S3 클라이언트 + Presigner 설정.
 * <p>
 * 자격증명/리전은 application-beta.yml 의 cloud.aws.* 값을 사용.
 * Bean 이름에 'fc' 접두어를 붙여 다른 모듈/서비스의 S3 빈과 충돌 회피.
 */
@Configuration
public class FcS3Config {

    @Value("${AWS_S3_ACCESS_KEY:${cloud.aws.credentials.access-key:}}")
    private String accessKey;

    @Value("${AWS_S3_SECRET_KEY:${cloud.aws.credentials.secret-key:}}")
    private String secretKey;

    @Value("${cloud.aws.region:ap-northeast-2}")
    private String region;

    @Bean(name = "fcS3Client")
    public S3Client fcS3Client() {
        if (accessKey == null || accessKey.isBlank() || "placeholder".equals(accessKey)) {
            return S3Client.builder().region(Region.of(region)).build();
        }
        return S3Client.builder()
                .region(Region.of(region))
                .credentialsProvider(StaticCredentialsProvider.create(
                        AwsBasicCredentials.create(accessKey, secretKey)))
                .build();
    }

    @Bean(name = "fcS3Presigner")
    public S3Presigner fcS3Presigner() {
        if (accessKey == null || accessKey.isBlank() || "placeholder".equals(accessKey)) {
            return S3Presigner.builder().region(Region.of(region)).build();
        }
        return S3Presigner.builder()
                .region(Region.of(region))
                .credentialsProvider(StaticCredentialsProvider.create(
                        AwsBasicCredentials.create(accessKey, secretKey)))
                .build();
    }
}
