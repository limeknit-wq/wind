package com.appdoggaebi.megaliferootback.fc.codef.bundle.dto;

import java.util.Map;

/**
 * Bundle resume 응답 — 3개 API 결과 묶음.
 *
 * 각 필드는 CODEF 원본 응답 ({result, data}) 그대로.
 * 호출 실패 시 errors 에 메시지가 채워지고 해당 필드는 null 일 수 있음.
 */
public class NhisBundleResponse {
    private final String id;
    private final Map<String, Object> treatment;
    private final Map<String, Object> healthCheckup;
    private final Map<String, Object> healthAge;
    private final Map<String, String> errors;

    public NhisBundleResponse(String id,
                              Map<String, Object> treatment,
                              Map<String, Object> healthCheckup,
                              Map<String, Object> healthAge,
                              Map<String, String> errors) {
        this.id = id;
        this.treatment = treatment;
        this.healthCheckup = healthCheckup;
        this.healthAge = healthAge;
        this.errors = errors;
    }

    public String getId() { return id; }
    public Map<String, Object> getTreatment() { return treatment; }
    public Map<String, Object> getHealthCheckup() { return healthCheckup; }
    public Map<String, Object> getHealthAge() { return healthAge; }
    public Map<String, String> getErrors() { return errors; }
}
