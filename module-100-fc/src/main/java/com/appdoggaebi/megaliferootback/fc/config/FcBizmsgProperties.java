package com.appdoggaebi.megaliferootback.fc.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * NCP 비즈메세지(알림톡 — Kakao Biz) 설정.
 *
 * AccessKey/SecretKey 는 NCP SENS(SMS) 와 동일 IAM 키 공유. 같은 env 변수에서 매핑.
 * 알림톡 ServiceId 는 SMS 와 별개 — 카카오비즈메시지 채널에 등록된 ID.
 *
 * application-beta.yml 의 {@code ncp.bizmsg.*} 키 매핑.
 */
@ConfigurationProperties(prefix = "ncp.bizmsg")
public class FcBizmsgProperties {

    /** SENS API base URL. SMS 와 동일 도메인, 경로만 /alimtalk/v2/... */
    private String apiBaseUrl = "https://sens.apigw.ntruss.com";

    /** NCP Access Key ID — HMAC 서명 헤더 (SMS 와 공유). */
    private String accessKey;

    /** NCP Secret Key — HMAC-SHA256 서명 (SMS 와 공유). */
    private String secretKey;

    /** 비즈메세지 서비스 ID — ncp:kkobizmsg:kr:XXXXXX:root 형식. */
    private String serviceId;

    /** 발신 채널 (카카오 비즈채널 검색 ID, 예: @주식회사sbt). */
    private String plusFriendId;

    /** AI 사전 설문지 알림톡 템플릿 코드 (NCP 콘솔에서 등록한 코드). */
    private String templateCodeSurvey;

    /** 알림톡 발송 실패 시 동일 본문을 SMS 로 폴백 발송할지 여부. */
    private boolean smsFallback = true;

    /**
     * 임시 — 알림톡 템플릿 검수 통과 전까지 모든 설문지 발송을 SMS 로 강제.
     * 검수 통과 후 false 로 변경 (또는 환경변수 NCP_BIZMSG_PRIMARY_SMS=false).
     * 라벨은 프론트에서 "알림톡" 그대로 유지.
     */
    private boolean primarySms = true;

    /** NCP SENS(SMS) 서비스 ID — alimtalk 검수중 임시 SMS 발송용. {@code ncp:sms:kr:XXXXXX:root} 형식. */
    private String sensServiceId;

    /** SMS 발신번호 (NCP 사전등록, 숫자만). */
    private String senderPhone;

    public String getApiBaseUrl() { return apiBaseUrl; }
    public void setApiBaseUrl(String apiBaseUrl) { this.apiBaseUrl = apiBaseUrl; }

    public String getAccessKey() { return accessKey; }
    public void setAccessKey(String accessKey) { this.accessKey = accessKey; }

    public String getSecretKey() { return secretKey; }
    public void setSecretKey(String secretKey) { this.secretKey = secretKey; }

    public String getServiceId() { return serviceId; }
    public void setServiceId(String serviceId) { this.serviceId = serviceId; }

    public String getPlusFriendId() { return plusFriendId; }
    public void setPlusFriendId(String plusFriendId) { this.plusFriendId = plusFriendId; }

    public String getTemplateCodeSurvey() { return templateCodeSurvey; }
    public void setTemplateCodeSurvey(String templateCodeSurvey) { this.templateCodeSurvey = templateCodeSurvey; }

    public boolean isSmsFallback() { return smsFallback; }
    public void setSmsFallback(boolean smsFallback) { this.smsFallback = smsFallback; }

    public boolean isPrimarySms() { return primarySms; }
    public void setPrimarySms(boolean primarySms) { this.primarySms = primarySms; }

    public String getSensServiceId() { return sensServiceId; }
    public void setSensServiceId(String sensServiceId) { this.sensServiceId = sensServiceId; }

    public String getSenderPhone() { return senderPhone; }
    public void setSenderPhone(String senderPhone) { this.senderPhone = senderPhone; }
}
