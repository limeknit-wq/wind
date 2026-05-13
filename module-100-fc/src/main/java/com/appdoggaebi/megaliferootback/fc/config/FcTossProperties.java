package com.appdoggaebi.megaliferootback.fc.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * 토스페이먼츠 결제위젯 v2 + Core API v1 설정.
 *
 * application-fc.yml 의 {@code fc.toss.*} 키 매핑.
 * 실키는 module-100-fc/secrets-fc.yml (gitignored) 또는 환경변수로 주입.
 *
 * 라이브 전환: 키 값만 live_* 로 교체, 코드 수정 없음.
 */
@ConfigurationProperties(prefix = "fc.toss")
public class FcTossProperties {

    /** 토스 Core REST API base URL (테스트/라이브 동일). */
    private String apiBaseUrl = "https://api.tosspayments.com";

    /** 위젯/SDK 클라이언트 키 (브라우저 노출 OK). test_ck_* 또는 test_gck_*. */
    private String clientKey;

    /** Core API 호출용 시크릿 키 (서버 전용). test_sk_* 또는 test_gsk_*. */
    private String secretKey;

    /** 웹훅 검증용 보안 키 (HMAC-SHA256 — 지급대행 이벤트 한정 사용). */
    private String webhookSecretKey;

    /** 결제 prepare 후 confirm 까지 유효시간(분). 토스 세션은 30분에 EXPIRED. */
    private int prepareTtlMinutes = 30;

    /** 가상계좌 입금기한(시간). 기본 7일=168h, 최대 30일=720h. */
    private int virtualAccountValidHours = 168;

    public String getApiBaseUrl() { return apiBaseUrl; }
    public void setApiBaseUrl(String apiBaseUrl) { this.apiBaseUrl = apiBaseUrl; }

    public String getClientKey() { return clientKey; }
    public void setClientKey(String clientKey) { this.clientKey = clientKey; }

    public String getSecretKey() { return secretKey; }
    public void setSecretKey(String secretKey) { this.secretKey = secretKey; }

    public String getWebhookSecretKey() { return webhookSecretKey; }
    public void setWebhookSecretKey(String webhookSecretKey) { this.webhookSecretKey = webhookSecretKey; }

    public int getPrepareTtlMinutes() { return prepareTtlMinutes; }
    public void setPrepareTtlMinutes(int prepareTtlMinutes) { this.prepareTtlMinutes = prepareTtlMinutes; }

    public int getVirtualAccountValidHours() { return virtualAccountValidHours; }
    public void setVirtualAccountValidHours(int virtualAccountValidHours) { this.virtualAccountValidHours = virtualAccountValidHours; }
}
