package com.appdoggaebi.megaliferootback.fc.codef.bundle.dto;

import java.util.Map;

/**
 * Bundle start 응답.
 *
 * 같은 id로 묶어 3개 API 의 1차 호출을 모두 수행한 결과를 반환.
 * 정상 흐름: 3개 모두 result.code = "CF-03002" (continue2Way=true) 가 옴 →
 * 사용자 PASS 1번 인증 → resume 호출 시 3개 twoWay 컨텍스트로 일괄 2차 호출.
 *
 * - id: 후속 resume 호출에 그대로 전달
 * - treatmentFirst / healthCheckupFirst / healthAgeFirst: 각 API의 CODEF 원본 응답
 *   (각 응답의 data 에 jobIndex/threadIndex/jti/twoWayTimestamp 포함)
 * - errors: 1차 호출 단계에서 발생한 예외 메시지 (해당 API 는 null 일 수 있음)
 */
public class NhisBundleStartResponse {
    private final String id;
    private final Map<String, Object> treatmentFirst;
    private final Map<String, Object> healthCheckupFirst;
    private final Map<String, Object> healthAgeFirst;
    private final Map<String, String> errors;

    public NhisBundleStartResponse(String id,
                                   Map<String, Object> treatmentFirst,
                                   Map<String, Object> healthCheckupFirst,
                                   Map<String, Object> healthAgeFirst,
                                   Map<String, String> errors) {
        this.id = id;
        this.treatmentFirst = treatmentFirst;
        this.healthCheckupFirst = healthCheckupFirst;
        this.healthAgeFirst = healthAgeFirst;
        this.errors = errors;
    }

    public String getId() { return id; }
    public Map<String, Object> getTreatmentFirst() { return treatmentFirst; }
    public Map<String, Object> getHealthCheckupFirst() { return healthCheckupFirst; }
    public Map<String, Object> getHealthAgeFirst() { return healthAgeFirst; }
    public Map<String, String> getErrors() { return errors; }
}
