package com.appdoggaebi.megaliferootback.rcproxy.common;

import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * root-common-back 호출 공통 설정.
 * 로컬: http://54.116.155.213:8080 (EIP, office IP whitelist 통과 시)
 * EC2: http://10.0.1.210:8080 (VPC private, 빠름)
 */
@ConfigurationProperties(prefix = "root.common")
public class RootCommonProperties {

    private String baseUrl;
    private int timeoutSeconds = 10;

    public String getBaseUrl() { return baseUrl; }
    public void setBaseUrl(String baseUrl) { this.baseUrl = baseUrl; }

    public int getTimeoutSeconds() { return timeoutSeconds; }
    public void setTimeoutSeconds(int timeoutSeconds) { this.timeoutSeconds = timeoutSeconds; }
}
