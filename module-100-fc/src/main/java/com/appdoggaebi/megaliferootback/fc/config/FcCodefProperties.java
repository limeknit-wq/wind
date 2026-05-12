package com.appdoggaebi.megaliferootback.fc.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "fc.codef")
public class FcCodefProperties {

    private BaseUrl baseUrl = new BaseUrl();
    private String clientId;
    private String clientSecret;
    private String publicKey;
    private int timeoutSeconds = 300;

    public BaseUrl getBaseUrl() { return baseUrl; }
    public void setBaseUrl(BaseUrl baseUrl) { this.baseUrl = baseUrl; }

    public String getClientId() { return clientId; }
    public void setClientId(String clientId) { this.clientId = clientId; }

    public String getClientSecret() { return clientSecret; }
    public void setClientSecret(String clientSecret) { this.clientSecret = clientSecret; }

    public String getPublicKey() { return publicKey; }
    public void setPublicKey(String publicKey) { this.publicKey = publicKey; }

    public int getTimeoutSeconds() { return timeoutSeconds; }
    public void setTimeoutSeconds(int timeoutSeconds) { this.timeoutSeconds = timeoutSeconds; }

    public static class BaseUrl {
        private String oauth;
        private String api;

        public String getOauth() { return oauth; }
        public void setOauth(String oauth) { this.oauth = oauth; }

        public String getApi() { return api; }
        public void setApi(String api) { this.api = api; }
    }
}
