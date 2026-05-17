package com.appdoggaebi.megaliferootback.config;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;
import software.amazon.awssdk.auth.credentials.AwsBasicCredentials;
import software.amazon.awssdk.auth.credentials.StaticCredentialsProvider;
import software.amazon.awssdk.regions.Region;
import software.amazon.awssdk.services.s3.presigner.S3Presigner;

@Configuration
@Profile("beta")
public class ConfigS3 {

    // EC2: 환경변수 AWS_S3_ACCESS_KEY 직접 사용
    // 로컬: secrets-app.yml의 cloud.aws.credentials.access-key 사용
    @Value("${AWS_S3_ACCESS_KEY:${cloud.aws.credentials.access-key:}}")
    private String accessKey;

    @Value("${AWS_S3_SECRET_KEY:${cloud.aws.credentials.secret-key:}}")
    private String secretKey;

    @Value("${cloud.aws.region:ap-northeast-2}")
    private String region;

    @Bean
    public S3Presigner s3Presigner() {
        if (accessKey == null || accessKey.isBlank()) {
            // S3 credentials 미설정 시 빈 생성 건너뜀 (로컬 개발 환경)
            return S3Presigner.builder().region(Region.of(region)).build();
        }
        return S3Presigner.builder().region(Region.of(region)).credentialsProvider(StaticCredentialsProvider.create(
                AwsBasicCredentials.create(accessKey, secretKey))).build();
    }
}
