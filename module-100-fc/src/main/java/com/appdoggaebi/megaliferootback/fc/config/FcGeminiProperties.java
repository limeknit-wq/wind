package com.appdoggaebi.megaliferootback.fc.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

@ConfigurationProperties(prefix = "fc.gemini")
public class FcGeminiProperties {

    private String baseUrl;
    private String apiKey;
    private String flashModel = "gemini-2.5-flash";
    private String proModel = "gemini-2.5-pro";
    private int retryDelayMs = 1500;

    public String getBaseUrl() { return baseUrl; }
    public void setBaseUrl(String baseUrl) { this.baseUrl = baseUrl; }

    public String getApiKey() { return apiKey; }
    public void setApiKey(String apiKey) { this.apiKey = apiKey; }

    public String getFlashModel() { return flashModel; }
    public void setFlashModel(String flashModel) { this.flashModel = flashModel; }

    public String getProModel() { return proModel; }
    public void setProModel(String proModel) { this.proModel = proModel; }

    public int getRetryDelayMs() { return retryDelayMs; }
    public void setRetryDelayMs(int retryDelayMs) { this.retryDelayMs = retryDelayMs; }
}
