package com.appdoggaebi.megaliferootback.fc.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * FC AI 사전 설문지 — 공개 URL 베이스 및 만료 정책.
 *
 * 알림톡 템플릿 버튼이 가리키는 도메인이 megalife-front 베타와 동일 호스트.
 * 토큰은 UUID v4 32자 hex (대시 제거) — public-base-url + "/" + token 으로 조립.
 */
@ConfigurationProperties(prefix = "fc.survey")
public class FcSurveyProperties {

    /** 공개 설문 페이지 베이스 URL (끝에 / 없이). 예: https://sbt-root.com/survey */
    private String publicBaseUrl = "https://sbt-root.com/survey";

    /** 토큰 만료 일수 (발송일시 기준). 기본 7일. */
    private int tokenExpireDays = 7;

    public String getPublicBaseUrl() { return publicBaseUrl; }
    public void setPublicBaseUrl(String publicBaseUrl) { this.publicBaseUrl = publicBaseUrl; }

    public int getTokenExpireDays() { return tokenExpireDays; }
    public void setTokenExpireDays(int tokenExpireDays) { this.tokenExpireDays = tokenExpireDays; }

    /** 토큰 + 베이스 URL 조합. */
    public String buildSurveyUrl(String token) {
        return publicBaseUrl + "/" + token;
    }
}
