package com.appdoggaebi.megaliferootback.fc.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * 외부 서비스 자격증명(크레딧포유 등) 저장 시 AES-256-GCM 암호화에 사용하는 키.
 * 키는 base64-encoded 32 bytes (= 256bit AES key).
 *
 * 한 번 정해지면 절대 변경 금지 — 변경 시 기존 암호문 모두 복호화 불가.
 */
@ConfigurationProperties(prefix = "fc.crypto")
public class FcCryptoProperties {

    /** base64(32B) AES-256 key */
    private String aesKey;

    public String getAesKey() { return aesKey; }
    public void setAesKey(String aesKey) { this.aesKey = aesKey; }
}
