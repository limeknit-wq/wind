package com.appdoggaebi.megaliferootback.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * 네이버 클라우드 플랫폼 SENS(Simple & Easy Notification Service) 설정.
 *
 * application-beta.yml 의 {@code ncp.sens.*} 키 매핑.
 * 실키는 app/secrets-app.yml (gitignored) 또는 환경변수 주입.
 */
@ConfigurationProperties(prefix = "ncp.sens")
public class NcpSensProperties {

    /** SENS API base URL (고정). */
    private String apiBaseUrl = "https://sens.apigw.ntruss.com";

    /** NCP Access Key ID — HMAC 서명 헤더용. */
    private String accessKey;

    /** NCP Secret Key — HMAC-SHA256 서명 생성용. 외부 노출 금지. */
    private String secretKey;

    /** SMS 서비스 ID — ncp:sms:kr:XXXXXX:root 형식. */
    private String serviceId;

    /** 발신번호 — NCP에 사전 등록된 번호 (숫자만, 예: 0212345678). */
    private String senderPhone;

    public String getApiBaseUrl() { return apiBaseUrl; }
    public void setApiBaseUrl(String apiBaseUrl) { this.apiBaseUrl = apiBaseUrl; }

    public String getAccessKey() { return accessKey; }
    public void setAccessKey(String accessKey) { this.accessKey = accessKey; }

    public String getSecretKey() { return secretKey; }
    public void setSecretKey(String secretKey) { this.secretKey = secretKey; }

    public String getServiceId() { return serviceId; }
    public void setServiceId(String serviceId) { this.serviceId = serviceId; }

    public String getSenderPhone() { return senderPhone; }
    public void setSenderPhone(String senderPhone) { this.senderPhone = senderPhone; }
}
