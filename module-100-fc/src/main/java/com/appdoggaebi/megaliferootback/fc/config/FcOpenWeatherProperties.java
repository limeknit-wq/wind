package com.appdoggaebi.megaliferootback.fc.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * OpenWeatherMap (api.openweathermap.org) — 무료 plan.
 * <p>endpoint 들이 v2.5 + v3.0 혼재. 우리는 v2.5 만 사용 (Current, Forecast, Air Pollution — 모두 free).
 */
@ConfigurationProperties(prefix = "fc.openweather")
public class FcOpenWeatherProperties {

    private String baseUrl = "https://api.openweathermap.org";
    private String apiKey;
    private int cacheTtlMinutes = 30;

    public String getBaseUrl() { return baseUrl; }
    public void setBaseUrl(String baseUrl) { this.baseUrl = baseUrl; }

    public String getApiKey() { return apiKey; }
    public void setApiKey(String apiKey) { this.apiKey = apiKey; }

    public int getCacheTtlMinutes() { return cacheTtlMinutes; }
    public void setCacheTtlMinutes(int cacheTtlMinutes) { this.cacheTtlMinutes = cacheTtlMinutes; }
}
