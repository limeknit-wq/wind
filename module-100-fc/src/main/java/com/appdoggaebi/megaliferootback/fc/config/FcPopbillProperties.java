package com.appdoggaebi.megaliferootback.fc.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * 팝빌(Popbill) 팩스 발송 설정.
 *
 * <p>키 출처: 팝빌 포털 → 연동정보 → LinkID / SecretKey.
 * 사업자번호는 메가라이프 본 사업자번호(하이픈 제거 10자리). 발신팩스번호는 팝빌 포털에서 사전 등록 필요.
 *
 * <ul>
 *   <li>linkId / secretKey — 연동 인증</li>
 *   <li>corpNum — 메가라이프 사업자번호 (10자리 숫자, 하이픈 X)</li>
 *   <li>senderNum — 기본 발신팩스번호 (팝빌 포털에서 사전 등록한 번호 1개)</li>
 *   <li>senderName — 발신자명 (기본값 "메가라이프")</li>
 *   <li>test — true 면 팝빌 테스트 환경 사용, false 면 운영</li>
 * </ul>
 */
@ConfigurationProperties(prefix = "fc.popbill")
public class FcPopbillProperties {

    private String linkId;
    private String secretKey;
    private String corpNum;
    /** 팝빌 회원 아이디 — 발신번호 관리 URL 등 회원 API 호출 시 필요. */
    private String userId;
    private String senderNum;
    private String senderName = "메가라이프";
    private boolean test = false;
    /** 팝빌 webhook 콜백 인증용 API KEY (X-API-Key 헤더 비교) */
    private String webhookKey;

    public String getLinkId() { return linkId; }
    public void setLinkId(String linkId) { this.linkId = linkId; }

    public String getSecretKey() { return secretKey; }
    public void setSecretKey(String secretKey) { this.secretKey = secretKey; }

    public String getCorpNum() { return corpNum; }
    public void setCorpNum(String corpNum) { this.corpNum = corpNum; }

    public String getUserId() { return userId; }
    public void setUserId(String userId) { this.userId = userId; }

    public String getSenderNum() { return senderNum; }
    public void setSenderNum(String senderNum) { this.senderNum = senderNum; }

    public String getSenderName() { return senderName; }
    public void setSenderName(String senderName) { this.senderName = senderName; }

    public boolean isTest() { return test; }
    public void setTest(boolean test) { this.test = test; }

    public String getWebhookKey() { return webhookKey; }
    public void setWebhookKey(String webhookKey) { this.webhookKey = webhookKey; }
}
